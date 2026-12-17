import Darwin
import Foundation
#if !PROVIDER_CHECK
import XCTest
@testable import LLMUsageStatus

final class ClaudeUsageProviderTests: XCTestCase {
    func testFallback() async throws { try await ClaudeProviderFixtures().fallback() }
    func testRestartAndRecovery() async throws { try await ClaudeProviderFixtures().restart() }
    func testCompetingSessions() async throws { try await ClaudeProviderFixtures().competingSessions() }
    func testDisableDuringScan() async throws { try await ClaudeProviderFixtures().disableDuringScan() }
}
#endif

/// Shared with the offline check. The cache uses wall time when seeding a new store.
struct ClaudeProviderFixtures {
    private let now = Date(timeIntervalSince1970: floor(Date().timeIntervalSince1970))
    private let root: URL = {
        let path = realpath(FileManager.default.temporaryDirectory.path, nil)!
        defer { free(path) }
        return URL(filePath: String(cString: path), directoryHint: .isDirectory)
            .appending(path: "Claude provider \(UUID())", directoryHint: .isDirectory)
    }()
    private var file: URL { root.appending(path: "Nudge/claude-status.json") }
    private var logs: URL { root.appending(path: "projects", directoryHint: .isDirectory) }
    private var sample: String {
        """
        {"private":"discard","rate_limits":{"five_hour":{"used_percentage":20,"resets_at":\(Int(now.timeIntervalSince1970)+3600)},
        "seven_day":{"used_percentage":65,"resets_at":\(Int(now.timeIntervalSince1970)+432000)}}}
        """
    }

    private func provider(after interval: TimeInterval = 0) -> ClaudeUsageProvider {
        let date = now + interval
        return ClaudeUsageProvider(snapshotReader: .init(applicationSupport: root),
                                   logAggregator: .init(root: logs, now: { date }), now: { date })
    }

    private func write(_ text: String) throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: file)
        try FileManager.default.setAttributes([.modificationDate: now - 60], ofItemAtPath: file.path)
    }

    private struct Failure: Error { let line: UInt }
    private func expect(_ condition: Bool, line: UInt = #line) throws {
        guard condition else { throw Failure(line: line) }
    }

    func fallback() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let source = provider()
        try expect(source.id == "claude" && source.displayName == "Claude Code")
        try expect(await source.refresh() == .notDetected)
        try FileManager.default.createDirectory(at: file, withIntermediateDirectories: true)
        try expect(await source.refresh() == .unavailable)
        try FileManager.default.removeItem(at: file)
        try write(sample)
        let expired = await provider(after: 432000).refresh()
        try write("{}")
        for state in [expired, await source.refresh()] {
            guard case .noActiveLimits(let section) = state else { throw Failure(line: #line) }
            try expect(section.headlines.isEmpty && section.meters.isEmpty && section.deadlines.isEmpty)
            try expect(section.glanceLine == SectionGlanceLine(SectionNote.claudeLimitsUnavailable.text))
        }
        try write("{")
        try expect(await source.refresh() == .unavailable)
        try FileManager.default.createDirectory(at: logs, withIntermediateDirectories: true)
        try FileManager.default.removeItem(at: file)
        guard case .populated(let unused) = await source.refresh() else { throw Failure(line: #line) }
        try expect(unused.glanceLine == SectionGlanceLine("No local usage (7 days)", isEstimate: true))
        try expect(unused.note == .claudeLimitsUnavailable)
        try write("{")
        let unreadable = logs.appending(path: "unreadable.jsonl")
        try Data("{}".utf8).write(to: unreadable)
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: unreadable.path)
        try expect(await source.refresh() == .unavailable)
        try FileManager.default.removeItem(at: unreadable)
        let stamp = ISO8601DateFormatter().string(from: now - 3600)
        let lines = """
        {"timestamp":"\(stamp)","message":{"role":"assistant","usage":{"input_tokens":140,"output_tokens":70,"cache_creation_input_tokens":10,"cache_read_input_tokens":5}}}
        malformed
        """
        try Data(lines.utf8).write(to: logs.appending(path: "session.jsonl"))
        guard case .populated(let local) = await source.refresh() else { throw Failure(line: #line) }
        try expect(local.historyContext?.source == .claudeLocalLogs)
        try expect(local.historyContext?.metrics.map(\.value) == [1, 140, 70, 10, 5])
        try expect(local.rows.map(\.value) == ["1", "140", "70", "10", "5", "1"])
        try expect(local.rows.allSatisfy(\.isEstimate) && local.headlines.isEmpty)
        try expect(local.glanceLine == SectionGlanceLine("1 session · 225 tokens · 7 days", isEstimate: true))
        try expect(local.note == .claudeLimitsUnavailable && local.lastUpdated == now - 3600)
        let overflow = lines.replacingOccurrences(of: ":140,", with: ":\(Int.max),")
        try Data(overflow.utf8).write(to: logs.appending(path: "session.jsonl"))
        try expect(await ClaudeLogAggregator(root: logs).aggregate() == .unavailable)
        try expect(await source.refresh() == .unavailable)
        let large = lines.replacingOccurrences(of: ":140,", with: ":\(Int.max / 2 + 1),")
        let session = logs.appending(path: "session.jsonl")
        try Data((large + "\n" + large).utf8).write(to: session)
        try expect(await source.refresh() == .unavailable)
        try Data(large.utf8).write(to: session)
        try Data(large.utf8).write(to: logs.appending(path: "second.jsonl"))
        try expect(await source.refresh() == .unavailable)
        try write(sample)
        guard case .populated(let week) = await provider(after: 3600).refresh() else { throw Failure(line: #line) }
        try expect(week.headlines.map(\.id) == ["seven-day"] && week.rows.isEmpty)
    }

    @MainActor
    func competingSessions() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let cache = SectionStateCache(fileURL: root.appending(path: "cache.json"))
        let history = UsageHistory(directory: root)
        func launch() -> UsageStore {
            UsageStore(provider: provider(), cache: cache, history: history, usesClaudeSnapshots: true)
        }
        try write(sample)
        let store = launch()
        await store.refresh(trigger: .panelOpen)?.value
        let original = store.section
        try expect(original?.headlines.count == 2 && !store.showingPreviousLimits)
        try write(#"{"session_id":"idle"}"#)
        await store.refresh(trigger: .panelOpen)?.value
        try expect(store.section == original && store.lastUpdated == now - 60 && store.showingPreviousLimits)
        try FileManager.default.createDirectory(at: logs, withIntermediateDirectories: true)
        let reopened = launch()
        try expect(reopened.showingPreviousLimits)
        await reopened.refresh(trigger: .panelOpen)?.value
        try expect(reopened.section == original && reopened.error == nil && reopened.showingPreviousLimits)
        try expect(reopened.displaySection(at: now + 3600)?.headlines.map(\.id) == ["seven-day"])
        try expect(reopened.displaySection(at: now + 432000)?.headlines.isEmpty == true)
        struct Archive: Decodable { let entries: [UsageHistory.Entry] }
        let data = try Data(contentsOf: root.appending(path: "claude.json"))
        let entries = try JSONDecoder().decode(Archive.self, from: data).entries
        try expect(entries.count == 3 && entries.dropFirst().allSatisfy { $0.section?.headlines.isEmpty == true })
        try expect(entries.last?.section?.historyContext?.source == .claudeLocalLogs)
        try write(#"{"rate_limits":{"seven_day":{"used_percentage":10,"resets_at":\#(Int(now.timeIntervalSince1970)+7200)}}}"#)
        await reopened.refresh()?.value
        try expect(reopened.section?.headlines.map(\.fractionLeft) == [0.9] && !reopened.showingPreviousLimits)
        let pending = reopened.refresh()
        reopened.clearClaudeOnDisable()
        await pending?.value
        try expect(reopened.section == nil && launch().section == nil && !reopened.loading)
        try write("{}")
        await reopened.refresh(trigger: .providerEnabled)?.value
        try expect(reopened.section?.glanceLine?.isEstimate == true && !reopened.showingPreviousLimits)
        try write(sample)
        await reopened.refresh()?.value
        try expect(reopened.section == original)
        try FileManager.default.removeItem(at: file)
        await reopened.refresh()?.value
        try expect(reopened.section?.glanceLine?.isEstimate == true && launch().section?.headlines.isEmpty == true)

        // Simulate another writer exactly when aggregation starts, without a timer.
        try write("{}")
        let duringScan = ClaudeLogAggregator(root: logs, now: {
            try? self.write(self.sample)
            return self.now
        })
        let fresh = ClaudeUsageProvider(snapshotReader: .init(applicationSupport: root),
                                        logAggregator: duringScan, now: { self.now })
        let cold = UsageStore(provider: fresh, usesClaudeSnapshots: true)
        await cold.refresh(trigger: .panelOpen)?.value
        try expect(cold.section == original && !cold.showingPreviousLimits)
    }

    @MainActor
    func disableDuringScan() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        try write("{}")
        try FileManager.default.createDirectory(at: logs, withIntermediateDirectories: true)
        // Hold the real aggregator at its clock read, after the first empty snapshot.
        let started = AsyncStream<Void>.makeStream()
        let resume = DispatchSemaphore(value: 0)
        let aggregator = ClaudeLogAggregator(root: logs, now: {
            started.continuation.yield(())
            _ = resume.wait(timeout: .now() + 5)
            return self.now
        })
        let source = ClaudeUsageProvider(snapshotReader: .init(applicationSupport: root),
                                         logAggregator: aggregator, now: { self.now })
        let responses = AsyncStream<ProviderSectionState>.makeStream()
        let cache = SectionStateCache(fileURL: root.appending(path: "cache.json"))
        let store = UsageStore(providerID: source.id, displayName: source.displayName, fetch: {
            let result = await source.refresh()
            // Observe the provider before the store discards a late result.
            responses.continuation.yield(result)
            started.continuation.finish()
            return result
        }, cache: cache, history: UsageHistory(directory: root), usesClaudeSnapshots: true)
        guard let task = store.refresh(trigger: .panelOpen) else { throw Failure(line: #line) }
        var scan = started.stream.makeAsyncIterator()
        guard await scan.next() != nil else { throw Failure(line: #line) }
        store.clearClaudeOnDisable()
        try write(sample)
        resume.signal()
        await task.value
        var results = responses.stream.makeAsyncIterator()
        try expect(await results.next() == .unavailable)
        try expect(task.isCancelled && store.section == nil && !store.loading)
        try expect(cache.loadSections()["claude"] == nil)
        try expect(!FileManager.default.fileExists(atPath: root.appending(path: "claude.json").path))
        await store.refresh(trigger: .providerEnabled)?.value
        try expect(store.section?.headlines.map(\.fractionLeft) == [0.8, 0.35])
    }

    @MainActor
    func restart() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        try write(sample)
        let cache = SectionStateCache(fileURL: root.appending(path: "cache.json"))
        let history = UsageHistory(directory: root)
        func launch() -> UsageStore {
            UsageStore(provider: provider(), cache: cache, history: history, usesClaudeSnapshots: true)
        }
        let first = launch()
        for store in UsagePreferences.enabledStores([first], enabled: ["codex"]) {
            await store.refresh(trigger: .panelOpen)?.value
        }
        let archive = root.appending(path: "claude.json")
        try expect(first.section == nil && !FileManager.default.fileExists(atPath: archive.path))
        await first.refresh(trigger: .providerEnabled)?.value
        guard let section = first.section else { throw Failure(line: #line) }
        try expect(section.historyContext == UsageHistoryContext(source: .claudeStatusLine))
        try expect(section.headlines.map(\.fractionLeft) == [0.8, 0.35])
        try expect(section.headlines.map(\.windowDuration) == [ResetWindow.fiveHours, ResetWindow.sevenDays])
        try expect(section.headlines.allSatisfy { !$0.isEstimate && $0.subMeters.isEmpty })
        try expect(section.deadlines.map(\.date) == [now + 3600, now + 432000])
        try expect(section.meters.map(\.fraction) == [0.2, 0.65])
        try expect(section.lastUpdated == now - 60 && section.note == nil)
        try write("{")
        let restarted = launch()
        try expect(restarted.section == section)
        await restarted.refresh(trigger: .panelOpen)?.value
        try expect(restarted.isStale && !restarted.isNotDetected)
        try expect(restarted.displaySection(at: now + 3600)?.headlines.map(\.id) == ["seven-day"])
        try expect(restarted.displaySection(at: now + 432000)?.headlines.isEmpty == true)
        try write(sample)
        await restarted.refresh()?.value
        try expect(!restarted.isStale && restarted.section == section)
        struct Archive: Decodable { let entries: [UsageHistory.Entry] }
        let data = try Data(contentsOf: archive)
        try expect(!String(decoding: data, as: UTF8.self).contains("discard"))
        let events = try JSONDecoder().decode(Archive.self, from: data).entries
        try expect(events.map(\.outcome) == [.success, .unavailable, .success])
        try expect(events[1].section == nil && events[2].boundaries.contains(.refreshFailed))
        try FileManager.default.removeItem(at: file)
        await restarted.refresh()?.value
        try expect(restarted.isNotDetected && launch().section == nil)
    }
}
