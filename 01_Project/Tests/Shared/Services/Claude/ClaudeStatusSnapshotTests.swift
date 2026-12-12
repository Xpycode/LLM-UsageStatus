import Darwin
import Foundation
#if !SNAPSHOT_CHECK
import XCTest
@testable import LLMUsageStatus

final class ClaudeStatusSnapshotTests: XCTestCase {
    func testSelection() async throws { try await SnapshotFixtures().selection() }
    func testBounds() async throws { try await SnapshotFixtures().bounds() }
    func testFileSafety() async throws { try await SnapshotFixtures().fileSafety() }
}
#endif

/// The offline executable runs the same cases without loading the app host.
struct SnapshotFixtures {
    // Foundation can abbreviate /private/tmp back to its symlink /tmp.
    private let root: URL = {
        let path = realpath(FileManager.default.temporaryDirectory.path, nil)!
        defer { free(path) }
        return URL(filePath: String(cString: path), directoryHint: .isDirectory)
    }()
        .appending(path: "Snapshot check \(UUID())", directoryHint: .isDirectory)
    private var standalone: URL { root.appending(path: "LLM-UsageStatus/claude-status.json") }
    private var nudge: URL { root.appending(path: "Nudge/claude-status.json") }
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let sample = #"{"rate_limits":{"five_hour":{"used_percentage":20,"resets_at":1800003600},"seven_day":{"used_percentage":65,"resets_at":1800432000}}}"#
    private var five: ClaudeStatusSnapshot.Window { .init(usedFraction: 0.2, resetsAt: now + 3600) }
    private var week: ClaudeStatusSnapshot.Window { .init(usedFraction: 0.65, resetsAt: now + 432000) }

    private func write(_ json: String, to path: URL, saved: Date? = nil) throws {
        try FileManager.default.createDirectory(at: path.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(json.utf8).write(to: path)
        try FileManager.default.setAttributes([.modificationDate: saved ?? now - 60], ofItemAtPath: path.path)
    }

    private struct Failure: Error {
        let line: UInt
        let actual: ClaudeStatusSnapshotReader.Outcome
        let expected: ClaudeStatusSnapshotReader.Outcome
    }

    private func expect(_ expected: ClaudeStatusSnapshotReader.Outcome, line: UInt = #line) async throws {
        let actual = await ClaudeStatusSnapshotReader(applicationSupport: root).read(now: now)
        guard actual == expected else { throw Failure(line: line, actual: actual, expected: expected) }
    }

    func selection() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        try await expect(.absent)
        try write(sample, to: nudge)
        let both = ClaudeStatusSnapshot(fiveHour: five, sevenDay: week, savedAt: now - 60)
        try await expect(.snapshot(both))
        for stale in ["", "{}", "{", #"{"rate_limits":{"five_hour":{"used_percentage":10,"resets_at":1800000000}}}"#] {
            try write(stale, to: standalone)
            try await expect(.snapshot(both))
        }
        try write(#"{"private":"discard","rate_limits":{"five_hour":{"used_percentage":20,"resets_at":1800003600},"seven_day":[]}}"#, to: standalone, saved: now - 120)
        try await expect(.snapshot(.init(fiveHour: five, sevenDay: nil, savedAt: now - 120)))
        try write(sample.replacingOccurrences(of: ":20,", with: ":true,"), to: standalone)
        try await expect(.snapshot(.init(fiveHour: nil, sevenDay: week, savedAt: now - 60)))
    }

    func bounds() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        for json in ["", "{}", #"{"rate_limits":null}"#, #"{"rate_limits":{}}"#] {
            try write(json, to: standalone)
            try await expect(.empty)
        }
        for json in ["{", "[]", #"{"rate_limits":false}"#] {
            try write(json, to: standalone)
            try await expect(.invalid)
        }
        func window(_ percentage: String, _ reset: String) throws {
            try write(#"{"rate_limits":{"five_hour":{"used_percentage":\#(percentage),"resets_at":\#(reset)}}}"#, to: standalone)
        }
        for bad in ["null", "true", "false", #""10""#, "1e400", "-1", "101"] {
            try window(bad, "1800003600")
            try await expect(.invalid)
        }
        for bad in ["null", "true", #""1800003600""#, "1800003600000", "1800018301", "1e400"] {
            try window("50", bad)
            try await expect(.invalid)
        }
        for expired in ["1799999999", "1800000000"] {
            try window("50", expired)
            try await expect(.empty)
        }
        for percent in [0.0, 12.5, 100.0] {
            try window(String(percent), "1800018300")
            let short = ClaudeStatusSnapshot.Window(usedFraction: percent / 100, resetsAt: now + 18300)
            try await expect(.snapshot(.init(fiveHour: short, sevenDay: nil, savedAt: now - 60)))
        }
        try write(sample.replacingOccurrences(of: "1800432000", with: "1800605101"), to: standalone)
        try await expect(.snapshot(.init(fiveHour: five, sevenDay: nil, savedAt: now - 60)))
        try write(sample.replacingOccurrences(of: "1800003600", with: "1800000000"), to: standalone)
        try await expect(.snapshot(.init(fiveHour: nil, sevenDay: week, savedAt: now - 60)))
        try write(sample, to: standalone, saved: now + 301)
        try await expect(.invalid)
        let atLimit = sample.padding(toLength: 1_048_576, withPad: " ", startingAt: 0)
        try write(atLimit, to: standalone)
        try await expect(.snapshot(.init(fiveHour: five, sevenDay: week, savedAt: now - 60)))
        try write(atLimit + " ", to: standalone)
        try await expect(.invalid)
    }

    func fileSafety() async throws {
        let manager = FileManager.default
        defer { try? manager.removeItem(at: root) }
        let target = root.appending(path: "Other/claude-status.json")
        try write(sample, to: target)
        let folder = standalone.deletingLastPathComponent()
        try manager.createSymbolicLink(at: folder, withDestinationURL: target.deletingLastPathComponent())
        try await expect(.readError)
        try manager.removeItem(at: folder)
        try manager.createDirectory(at: folder, withIntermediateDirectories: true)
        try manager.createSymbolicLink(at: standalone, withDestinationURL: target)
        try await expect(.readError)
        try manager.removeItem(at: standalone)
        try manager.createDirectory(at: standalone, withIntermediateDirectories: false)
        try await expect(.readError)
        try manager.removeItem(at: standalone)
        guard mkfifo(standalone.path, 0o600) == 0 else { throw CocoaError(.fileWriteUnknown) }
        try await expect(.readError)
        try write(sample, to: nudge)
        try await expect(.snapshot(.init(fiveHour: five, sevenDay: week, savedAt: now - 60)))
    }
}
