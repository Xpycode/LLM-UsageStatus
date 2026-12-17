import Foundation
import os

/// A bounded local archive of observations. Failure events never carry retained display values.
/// The provider snapshot preserves numeric gauges, resets, estimate flags, and display rows;
/// historyContext additionally retains source/account scope and unformatted numeric quantities.
actor UsageHistory {
    enum Outcome: String, Codable, Sendable { case success, unavailable, notDetected }
    enum Boundary: String, Codable, Sendable {
        case sourceChanged, accountChanged, identityUnknown, windowReset, balanceIncreased
        case counterDecreased, configurationChanged, clockMovedBackwards, refreshFailed
    }
    struct Entry: Codable, Sendable {
        let observedAt: Date
        let trigger: UsageRefreshTrigger
        let outcome: Outcome
        let section: ProviderSection?
        let boundaries: [Boundary]
    }
    private struct Archive: Codable {
        var version = 1
        var entries: [Entry] = []
    }
    static let retention: TimeInterval = 30 * 86_400
    static let entryLimit = 10_000
    private let directory: URL
    private static let logger = Logger(subsystem: "com.sim.LLM-UsageStatus", category: "UsageHistory")

    init(directory: URL? = nil) {
        self.directory = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appending(path: "LLM-UsageStatus/history", directoryHint: .isDirectory)
    }

    /// Returns false on an I/O/schema error; the caller must still publish the fresh HUD data.
    @discardableResult
    func record(providerID: String, state: ProviderSectionState, trigger: UsageRefreshTrigger,
                observedAt: Date = Date()) -> Bool {
        // Provider IDs are app-owned, never paths from external data.
        guard ["codex", "claude", "vibe"].contains(providerID), observedAt.timeIntervalSinceReferenceDate.isFinite else { return false }
        let url = directory.appending(path: "\(providerID).json")
        do {
            var archive = Archive()
            do {
                archive = try JSONDecoder().decode(Archive.self, from: Data(contentsOf: url))
                // Leave newer schemas untouched, rather than silently destroying their records.
                guard archive.version == 1 else { return false }
            } catch CocoaError.fileReadNoSuchFile {
                // First successful write creates the archive.
            }
            let clockMoved = archive.entries.last.map { $0.observedAt > observedAt } ?? false
            archive.entries.removeAll { $0.observedAt < observedAt.addingTimeInterval(-Self.retention) || $0.observedAt > observedAt }
            let outcome: Outcome
            let section: ProviderSection?
            switch state {
            case .populated(let value), .noActiveLimits(let value): outcome = .success; section = value
            case .unavailable: outcome = .unavailable; section = nil
            case .notDetected: outcome = .notDetected; section = nil
            }
            var boundaries: [Boundary] = clockMoved ? [.clockMovedBackwards] : []
            if let section {
                if let previous = archive.entries.last(where: { $0.outcome == .success })?.section {
                    boundaries += Self.boundaries(from: previous, to: section)
                } else if section.historyContext?.source == .claudeEndpoint
                            || section.historyContext?.source == .claudeStatusLine {
                    boundaries.append(.identityUnknown)
                }
                if let last = archive.entries.last, last.outcome != .success { boundaries.append(.refreshFailed) }
            }
            archive.entries.append(Entry(observedAt: observedAt, trigger: trigger, outcome: outcome,
                                         section: section, boundaries: boundaries))
            if archive.entries.count > Self.entryLimit { archive.entries.removeFirst(archive.entries.count - Self.entryLimit) }
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try JSONEncoder().encode(archive).write(to: url, options: .atomic)
            return true
        } catch {
            // Corrupt/unreadable files remain intact for recovery; no payloads or account data in logs.
            Self.logger.error("Could not append provider history; existing archive left intact")
            return false
        }
    }

    nonisolated static func boundaries(from previous: ProviderSection, to current: ProviderSection) -> [Boundary] {
        var result: [Boundary] = []
        guard let before = previous.historyContext, let after = current.historyContext else { return [.identityUnknown] }
        guard before.source == after.source else {
            return after.source == .claudeStatusLine ? [.sourceChanged, .identityUnknown] : [.sourceChanged]
        }
        if before.accountScope != after.accountScope { return [.accountChanged] }
        if after.source == .claudeStatusLine ||
            ((after.source == .codexEndpoint || after.source == .claudeEndpoint) && after.accountScope == nil) {
            result.append(.identityUnknown)
        }
        if previous.headlines.map(\.resetsAt) != current.headlines.map(\.resetsAt)
            || previous.headlines.map(\.id) != current.headlines.map(\.id) {
            result.append(.windowReset)
        }
        // A drop in used allowance can also be a manual reset within an unchanged window.
        if current.meters.contains(where: { meter in
            previous.meters.contains { $0.id == meter.id && meter.fraction < $0.fraction }
        }) { result.append(.windowReset) }
        if current.headlines.contains(where: { headline in
            guard let old = previous.headlines.first(where: { $0.id == headline.id }) else { return false }
            return headline.fractionLeft > old.fractionLeft || headline.subMeters.contains { sub in
                old.subMeters.contains { $0.id == sub.id && sub.fraction < $0.fraction }
            }
        }) { result.append(.windowReset) }
        for metric in after.metrics {
            guard let old = before.metrics.first(where: { $0.id == metric.id && $0.unit == metric.unit && $0.kind == metric.kind }) else { continue }
            if metric.kind == .balance, metric.value > old.value { result.append(.balanceIncreased) }
            if metric.kind == .cumulative, metric.value < old.value { result.append(.counterDecreased) }
        }
        if before.metrics.filter({ $0.kind == .configuration }) != after.metrics.filter({ $0.kind == .configuration }) {
            result.append(.configurationChanged)
        }
        return Array(Set(result)).sorted { $0.rawValue < $1.rawValue }
    }
}
