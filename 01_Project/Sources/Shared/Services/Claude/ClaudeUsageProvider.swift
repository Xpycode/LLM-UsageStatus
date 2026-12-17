import Foundation

/// Read status line snapshots on demand. Only scan transcripts when neither
/// snapshot has an active window, and never infer an allowance from token totals.
struct ClaudeUsageProvider: Provider {
    let id = "claude"
    let displayName = "Claude Code"

    private let snapshotReader: ClaudeStatusSnapshotReader
    private let logAggregator: ClaudeLogAggregator
    private let now: @Sendable () -> Date

    init(snapshotReader: ClaudeStatusSnapshotReader = ClaudeStatusSnapshotReader(),
         logAggregator: ClaudeLogAggregator = ClaudeLogAggregator(),
         now: @escaping @Sendable () -> Date = { Date() }) {
        self.snapshotReader = snapshotReader
        self.logAggregator = logAggregator
        self.now = now
    }

    func refresh() async -> ProviderSectionState {
        let observedAt = now()
        var outcome = await snapshotReader.read(now: observedAt)
        guard !Task.isCancelled else { return .unavailable }
        if case .snapshot(let snapshot) = outcome { return .populated(Self.section(for: snapshot)) }
        let logs = await logAggregator.aggregate()
        guard !Task.isCancelled else { return .unavailable }
        // A second session can publish usable limits during a slow transcript
        // scan. Check once more before committing to estimates, even on first launch.
        if outcome == .empty { outcome = await snapshotReader.read(now: now()) }
        if case .snapshot(let snapshot) = outcome { return .populated(Self.section(for: snapshot)) }
        switch logs {
        case .summarized(let summary):
            let fallback = Self.section(for: summary)
            return outcome == .empty ? .noActiveLimits(fallback) : .populated(fallback)
        case .unavailable:
            return .unavailable
        case .notDetected:
            guard outcome == .empty else { return outcome == .absent ? .notDetected : .unavailable }
            // There is evidence of Claude, but no reading or file date to display.
            var waiting = ProviderSection(glanceLine: SectionGlanceLine(SectionNote.claudeLimitsUnavailable.text),
                                          lastUpdated: observedAt)
            waiting.historyContext = UsageHistoryContext(source: .claudeStatusLine)
            return .noActiveLimits(waiting)
        }
    }

    static func section(for snapshot: ClaudeStatusSnapshot) -> ProviderSection {
        var meters: [SectionMeter] = []
        var deadlines: [SectionDeadline] = []
        var headlines: [SectionHeadline] = []

        func append(_ window: ClaudeStatusSnapshot.Window?, id: String, label: String, duration: TimeInterval) {
            guard let window,
                  let meter = SectionMeter(id: "\(id)-limit", label: label, fraction: window.usedFraction),
                  let headline = SectionHeadline(id: id, windowLabel: label, fractionLeft: 1 - window.usedFraction,
                                                 resetsAt: window.resetsAt, windowDuration: duration) else { return }
            meters.append(meter)
            deadlines.append(SectionDeadline(id: "\(id)-reset", label: label, date: window.resetsAt))
            headlines.append(headline)
        }
        append(snapshot.fiveHour, id: "five-hour", label: "5-hour limit", duration: ResetWindow.fiveHours)
        append(snapshot.sevenDay, id: "seven-day", label: "7-day limit", duration: ResetWindow.sevenDays)

        var section = ProviderSection(meters: meters, deadlines: deadlines, headlines: headlines,
                                      lastUpdated: snapshot.savedAt)
        section.historyContext = UsageHistoryContext(source: .claudeStatusLine)
        return section
    }

    static func section(for summary: ClaudeLogSummary) -> ProviderSection {
        var rows = [
            SectionRow(id: "sessions", label: "Sessions (7 days)",
                       value: summary.sessions.count.formatted(), isEstimate: true),
            SectionRow(id: "input-tokens", label: "Input tokens (7 days)",
                       value: summary.totals.inputTokens.formatted(), isEstimate: true),
            SectionRow(id: "output-tokens", label: "Output tokens (7 days)",
                       value: summary.totals.outputTokens.formatted(), isEstimate: true),
            SectionRow(id: "cache-creation-tokens", label: "Cache creation (7 days)",
                       value: summary.totals.cacheCreationInputTokens.formatted(), isEstimate: true),
            SectionRow(id: "cache-read-tokens", label: "Cache read (7 days)",
                       value: summary.totals.cacheReadInputTokens.formatted(), isEstimate: true),
        ]
        if summary.malformedLines > 0 {
            rows.append(SectionRow(id: "malformed-lines", label: "Skipped malformed lines",
                                   value: summary.malformedLines.formatted(), isEstimate: true))
        }
        // The newest transcript activity is the closest honest value for when
        // these aggregates were produced; an unused store falls back to the
        // window start.
        let lastUpdated = summary.sessions.map(\.lastActivity).max() ?? summary.windowStart
        var section = ProviderSection(rows: rows, glanceLine: fallbackGlanceLine(for: summary),
                                      note: .claudeLimitsUnavailable, lastUpdated: lastUpdated)
        section.historyContext = UsageHistoryContext(source: .claudeLocalLogs, metrics: [
            .init(id: "sessions", value: Decimal(summary.sessions.count), unit: "sessions", kind: .rollingWindow, isEstimate: true, windowSeconds: 604800),
            .init(id: "input-tokens", value: Decimal(summary.totals.inputTokens), unit: "tokens", kind: .rollingWindow, isEstimate: true, windowSeconds: 604800),
            .init(id: "output-tokens", value: Decimal(summary.totals.outputTokens), unit: "tokens", kind: .rollingWindow, isEstimate: true, windowSeconds: 604800),
            .init(id: "cache-creation-tokens", value: Decimal(summary.totals.cacheCreationInputTokens), unit: "tokens", kind: .rollingWindow, isEstimate: true, windowSeconds: 604800),
            .init(id: "cache-read-tokens", value: Decimal(summary.totals.cacheReadInputTokens), unit: "tokens", kind: .rollingWindow, isEstimate: true, windowSeconds: 604800),
        ])
        return section
    }

    private static func fallbackGlanceLine(for summary: ClaudeLogSummary) -> SectionGlanceLine {
        guard !summary.sessions.isEmpty else {
            return SectionGlanceLine("No local usage (7 days)", isEstimate: true)
        }
        let sessions = summary.sessions.count == 1
            ? "1 session" : "\(summary.sessions.count) sessions"
        let tokens = summary.totals.totalTokens.formatted(.number.notation(.compactName).locale(.current))
        return SectionGlanceLine("\(sessions) · \(tokens) tokens · 7 days", isEstimate: true)
    }
}
