import Darwin
import Foundation

struct ClaudeStatusSnapshot: Equatable, Sendable {
    struct Window: Equatable, Sendable {
        let usedFraction: Double
        let resetsAt: Date
    }

    let fiveHour: Window?
    let sevenDay: Window?
    /// Local file modification time. The status line can rewrite unchanged readings.
    let savedAt: Date
}

struct ClaudeStatusSnapshotReader: Sendable {
    enum Outcome: Equatable, Sendable {
        case snapshot(ClaudeStatusSnapshot)
        case absent
        case empty  // File present without active limits.
        case invalid
        case readError
    }

    private let applicationSupport: URL
    private static let maximumBytes = 1_048_576
    private static let clockSkew: TimeInterval = 300

    init(applicationSupport: URL = .applicationSupportDirectory) {
        self.applicationSupport = applicationSupport
    }

    // Keep file work in the refresh task so disabling Claude cancels both reads.
    nonisolated func read(now: Date = Date()) async -> Outcome {
        var fallback = Outcome.absent
        for folder in ["LLM-UsageStatus", "Nudge"] {
            let url = applicationSupport.appending(path: "\(folder)/claude-status.json", directoryHint: .notDirectory)
            guard !Task.isCancelled else { return .readError }
            let result = Self.readFile(url, now: now)
            switch result {
            case .snapshot: return result
            case .readError: fallback = .readError
            case .invalid where fallback != .readError: fallback = .invalid
            case .empty where fallback == .absent: fallback = .empty
            default: break
            }
        }
        return fallback
    }

    private static func readFile(_ url: URL, now: Date) -> Outcome {
        // Reject links in every component and never wait for a FIFO writer.
        let fd = open(url.path, O_RDONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW_ANY)
        guard fd >= 0 else { return errno == ENOENT ? .absent : .readError }
        defer { close(fd) }
        var info = stat()
        guard fstat(fd, &info) == 0, info.st_mode & S_IFMT == S_IFREG else { return .readError }
        let modified = info.st_mtimespec
        let savedAt = Date(timeIntervalSince1970: Double(modified.tv_sec) + Double(modified.tv_nsec) / 1e9)
        guard info.st_size <= maximumBytes, savedAt <= now + clockSkew else { return .invalid }

        // Bound the read independently of stat, including concurrent in-place writes.
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 16_384)
        while true {
            guard !Task.isCancelled else { return .readError }
            let count = Darwin.read(fd, &buffer, min(buffer.count, maximumBytes + 1 - data.count))
            if count < 0 && errno == EINTR { continue }
            guard count >= 0 else { return .readError }
            if count == 0 { break }
            data.append(buffer, count: count)
            guard data.count <= maximumBytes else { return .readError }
        }
        // An in-place rewrite can mix two snapshots even when the JSON still decodes.
        var after = stat()
        guard fstat(fd, &after) == 0,
              after.st_size == info.st_size, data.count == after.st_size,
              after.st_mtimespec.tv_sec == modified.tv_sec,
              after.st_mtimespec.tv_nsec == modified.tv_nsec else { return .readError }
        guard !data.isEmpty else { return .empty }
        guard let payload = try? JSONDecoder().decode(Payload.self, from: data) else { return .invalid }
        guard let limits = payload.rate_limits else { return .empty }
        let five = limits.fiveHour?.active(at: now, duration: 5 * 3600)
        let week = limits.sevenDay?.active(at: now, duration: 7 * 86400)
        if five == nil && week == nil {
            return limits.fiveHour?.invalid(at: now, duration: 5 * 3600) == true
                || limits.sevenDay?.invalid(at: now, duration: 7 * 86400) == true ? .invalid : .empty
        }
        return .snapshot(.init(fiveHour: five, sevenDay: week, savedAt: savedAt))
    }

    private struct Payload: Decodable {
        let rate_limits: Limits?
    }

    private struct Limits: Decodable {
        let fiveHour: Reading?
        let sevenDay: Reading?

        enum Keys: String, CodingKey { case five_hour, seven_day }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: Keys.self)
            func reading(_ key: Keys) -> Reading? {
                do { return try container.decodeIfPresent(Reading.self, forKey: key) }
                catch { return Reading(used_percentage: nil, resets_at: nil) }
            }
            fiveHour = reading(.five_hour)
            sevenDay = reading(.seven_day)
        }
    }

    private struct Reading: Decodable {
        let used_percentage: Double?
        let resets_at: Double?

        func invalid(at now: Date, duration: TimeInterval) -> Bool {
            guard let used_percentage, (0...100).contains(used_percentage),
                  let resets_at, resets_at.isFinite, resets_at > 0,
                  resets_at <= now.timeIntervalSince1970 + duration + clockSkew else { return true }
            return false
        }

        func active(at now: Date, duration: TimeInterval) -> ClaudeStatusSnapshot.Window? {
            guard !invalid(at: now, duration: duration), let used_percentage, let resets_at,
                  resets_at > now.timeIntervalSince1970 else { return nil }
            return .init(usedFraction: used_percentage / 100, resetsAt: Date(timeIntervalSince1970: resets_at))
        }
    }
}
