import Foundation

/// The shell drives the packaged helper. Synthetic files replace Claude Code and Nudge.
/// Exercise the same store as the HUD without launching the app or using live defaults.
@main
enum ClaudeIntegrationCheck {
    struct Archive: Decodable {
        let version: Int
        let entries: [UsageHistory.Entry]
    }

    @MainActor static func main() async throws {
        let home = URL(filePath: CommandLine.arguments[1], directoryHint: .isDirectory)
        let now = Date(timeIntervalSince1970: Double(CommandLine.arguments[2])!)
        let support = home.appending(path: "Library/Application Support")
        let root = support.appending(path: "LLM-UsageStatus")
        let snapshot = root.appending(path: "claude-status.json")
        let nudge = support.appending(path: "Nudge/claude-status.json")
        let cacheFile = root.appending(path: "last-sections.json")
        let cache = SectionStateCache(fileURL: cacheFile)
        let directory = root.appending(path: "history")
        let history = UsageHistory(directory: directory)
        let provider = ClaudeUsageProvider(snapshotReader: .init(applicationSupport: support),
                                           logAggregator: .init(root: home.appending(path: ".claude/projects")),
                                           now: { now })
        func launch() -> UsageStore {
            UsageStore(provider: provider, cache: cache, history: history, usesClaudeSnapshots: true)
        }

        // Frozen 0.4 wire format, independent of the current encoder.
        let legacy = """
        {"claude":{"rows":[],"meters":[],"deadlines":[],"lastUpdated":800000000,
          "historyContext":{"source":"claudeEndpoint","metrics":[]},
          "headlines":[{"id":"seven-day","windowLabel":"Weekly","fractionLeft":0.6,
            "resetsAt":\((now + 3600).timeIntervalSinceReferenceDate),
            "subMeters":[{"id":"fable","label":"Fable","fraction":0.2,"isEstimate":false}]}]}}
        """
        try Data(legacy.utf8).write(to: cacheFile)
        precondition(cache.loadSections()["claude"]?.headlines.first?.subMeters.first?.id == "fable")
        let store = launch()
        precondition(store.section == nil && store.lastUpdated == nil)
        await store.refresh(trigger: .panelOpen)?.value
        let captured = store.displaySection(at: now)
        precondition(captured?.headlines.map(\.fractionLeft) == [0.8, 0.35])
        precondition(captured?.meters.map(\.fraction) == [0.2, 0.65])
        precondition(captured?.deadlines.map(\.date) == [now + 3600, now + 432000])
        precondition(captured?.headlines.allSatisfy { !$0.isEstimate && $0.subMeters.isEmpty } == true)
        precondition(launch().section == captured)
        precondition(store.displaySection(at: now + 3600)?.headlines.map(\.id) == ["seven-day"])
        precondition(store.displaySection(at: now + 432000)?.headlines.isEmpty == true)
        precondition(store.section?.deadlines.count == 2)

        let files = FileManager.default
        try files.removeItem(at: snapshot)
        try files.createDirectory(at: nudge.deletingLastPathComponent(), withIntermediateDirectories: true)
        let input = """
        {"private":"SENTINEL","rate_limits":{"seven_day":{"used_percentage":25,"resets_at":\(now.timeIntervalSince1970 + 86400)}}}
        """
        try Data(input.utf8).write(to: nudge)
        await store.refresh(trigger: .panelOpen)?.value
        let weekly = store.displaySection(at: now)
        precondition(weekly?.headlines.map(\.fractionLeft) == [0.75])
        precondition(weekly?.headlines.first?.id == "seven-day")
        try files.removeItem(at: nudge)
        await store.refresh(trigger: .panelOpen)?.value
        precondition(store.isNotDetected && store.section == nil && launch().section == nil)

        let data = try Data(contentsOf: directory.appending(path: "claude.json"))
        precondition(!String(decoding: data, as: UTF8.self).contains("SENTINEL"))
        let archive = try JSONDecoder().decode(Archive.self, from: data)
        precondition(archive.version == 1)
        precondition(archive.entries.map(\.outcome) == [.success, .success, .notDetected])
        precondition(archive.entries.map(\.section) == [captured, weekly, nil])
        for entry in archive.entries.prefix(2) {
            precondition(entry.section?.historyContext == UsageHistoryContext(source: .claudeStatusLine))
            precondition(entry.boundaries.contains(.identityUnknown))
        }
        print("Packaged capture, legacy cache, expiry, Nudge, absence and persisted history passed")
    }
}
