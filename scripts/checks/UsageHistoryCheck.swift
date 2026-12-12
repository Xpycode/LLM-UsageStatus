import Foundation

@main struct UsageHistoryCheck {
    struct Archive: Codable { var version = 1; var entries: [UsageHistory.Entry] }
    static func main() async throws {
        func check(_ value: @autoclosure () throws -> Bool) rethrows { let passed = try value(); precondition(passed) }
        let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { do { try FileManager.default.removeItem(at: root) } catch { fatalError("Cleanup failed") } }
        let now = Date()
        let history = UsageHistory(directory: root)
        func section(scope: String? = "hashed-test-account", reset: Double = 3600,
                     balance: Decimal = 100, source: UsageHistoryContext.Source = .codexEndpoint) -> ProviderSection {
            var value = ProviderSection(rows: [.init(id: "credits", label: "Credits", value: "localized display")],
                headlines: [SectionHeadline(id: "weekly", windowLabel: "Weekly limit", fractionLeft: 0.6,
                                            resetsAt: now.addingTimeInterval(reset))!], lastUpdated: now.addingTimeInterval(-120))
            value.historyContext = UsageHistoryContext(source: source, accountScope: scope,
                metrics: [.init(id: "credits", value: balance, unit: "credits", kind: .balance)])
            return value
        }
        func read(_ provider: String) throws -> Archive {
            try JSONDecoder().decode(Archive.self, from: Data(contentsOf: root.appending(path: "\(provider).json")))
        }
        let first = section()
        let recorded = await history.record(providerID: "codex", state: .populated(first), trigger: .panelOpen, observedAt: now)
        precondition(recorded)
        var saved = try read("codex")
        precondition(saved.entries.count == 1 && saved.entries[0].section == first)
        precondition(saved.entries[0].observedAt != saved.entries[0].section!.lastUpdated)
        _ = await history.record(providerID: "codex", state: .unavailable, trigger: .panelOpen, observedAt: now.addingTimeInterval(1))
        _ = await history.record(providerID: "codex", state: .notDetected, trigger: .panelOpen, observedAt: now.addingTimeInterval(2))
        saved = try read("codex")
        precondition(saved.entries.count == 3 && saved.entries[1].section == nil && saved.entries[2].section == nil)
        _ = await UsageHistory(directory: root).record(providerID: "codex", state: .populated(first), trigger: .panelOpen, observedAt: now.addingTimeInterval(3))
        saved = try read("codex")
        precondition(saved.entries.count == 4 && saved.entries.last!.boundaries.contains(.refreshFailed))
        precondition(UsageHistory.boundaries(from: first, to: section(scope: "other")) == [.accountChanged])
        precondition(UsageHistory.boundaries(from: first, to: section(source: .claudeLocalLogs)) == [.sourceChanged])
        precondition(UsageHistory.boundaries(from: first, to: section(balance: 200)).contains(.balanceIncreased))
        precondition(UsageHistory.boundaries(from: first, to: section(reset: 7200)).contains(.windowReset))
        var cumulativeBefore = section(source: .vibeLocalLogs)
        cumulativeBefore.historyContext!.metrics = [
            .init(id: "tokens-total", value: 1000, unit: "tokens", kind: .cumulative),
            .init(id: "budget", value: 100, unit: "USD", kind: .configuration),
            .init(id: "tokens-24h", value: 500, unit: "tokens", kind: .rollingWindow, isEstimate: true, windowSeconds: 86400),
        ]
        var cumulativeAfter = cumulativeBefore
        cumulativeAfter.historyContext!.metrics = [
            .init(id: "tokens-total", value: 800, unit: "tokens", kind: .cumulative),
            .init(id: "budget", value: 200, unit: "USD", kind: .configuration),
            .init(id: "tokens-24h", value: 300, unit: "tokens", kind: .rollingWindow, isEstimate: true, windowSeconds: 86400),
        ]
        let changes = UsageHistory.boundaries(from: cumulativeBefore, to: cumulativeAfter)
        precondition(changes.contains(.counterDecreased) && changes.contains(.configurationChanged))
        precondition(!changes.contains(.balanceIncreased))
        let roundTrip = try JSONDecoder().decode(ProviderSection.self, from: JSONEncoder().encode(cumulativeAfter))
        precondition(roundTrip == cumulativeAfter && roundTrip.historyContext!.metrics[2].isEstimate)
        let unknown = section(scope: nil, source: .claudeEndpoint)
        precondition(UsageHistory.boundaries(from: unknown, to: unknown).contains(.identityUnknown))
        for provider in ["claude", "vibe"] {
            _ = await history.record(providerID: provider, state: .populated(section(source: .vibeLocalLogs)), trigger: .panelOpen, observedAt: now)
            try check(try read(provider).entries.count == 1)
        }
        // Thirty-day pruning and timestamp rollback are independent of provider source time.
        _ = await history.record(providerID: "codex", state: .populated(first), trigger: .panelOpen, observedAt: now.addingTimeInterval(31 * 86400))
        saved = try read("codex")
        precondition(saved.entries.count == 1)
        _ = await history.record(providerID: "codex", state: .populated(first), trigger: .manual, observedAt: now)
        saved = try read("codex")
        precondition(saved.entries.count == 1 && saved.entries[0].boundaries.contains(.clockMovedBackwards))
        // Corruption/newer schemas are left intact; UI data need not be lost with them.
        let file = root.appending(path: "codex.json")
        let corrupt = Data("invalid".utf8)
        try corrupt.write(to: file)
        let corruptedResult = await history.record(providerID: "codex", state: .populated(first), trigger: .panelOpen, observedAt: now)
        precondition(!corruptedResult)
        try check(try Data(contentsOf: file) == corrupt)
        let future = try JSONEncoder().encode(Archive(version: 999, entries: []))
        try future.write(to: file)
        let futureResult = await history.record(providerID: "codex", state: .populated(first), trigger: .panelOpen, observedAt: now)
        precondition(!futureResult)
        try check(try Data(contentsOf: file) == future)
        // Hard cap is exercised without 10,000 disk rewrites.
        let entry = UsageHistory.Entry(observedAt: now, trigger: .panelOpen, outcome: .success, section: first, boundaries: [])
        try JSONEncoder().encode(Archive(entries: Array(repeating: entry, count: UsageHistory.entryLimit))).write(to: file)
        _ = await history.record(providerID: "codex", state: .populated(first), trigger: .panelOpen, observedAt: now)
        try check(try read("codex").entries.count == UsageHistory.entryLimit)
        // Actual store integration: cache seed adds nothing; successful and failed fetches differ.
        let cache = SectionStateCache(fileURL: root.appending(path: "seed.json"))
        cache.store(first, for: "vibe")
        let beforeSeed = try read("vibe").entries.count
        let seeded = UsageStore(providerID: "vibe", displayName: "Vibe", fetch: { .populated(first) }, cache: cache, history: history)
        precondition(seeded.section == first)
        try check(try read("vibe").entries.count == beforeSeed)
        await seeded.refresh(trigger: .panelOpen)?.value
        let populatedArchive = try read("vibe")
        precondition(populatedArchive.entries.count == beforeSeed + 1 && populatedArchive.entries.last!.section == first)
        let store = UsageStore(providerID: "vibe", displayName: "Vibe", fetch: { .unavailable }, history: history)
        let task = store.refresh(trigger: .panelOpen)
        await task?.value
        let storeArchive = try read("vibe")
        precondition(storeArchive.entries.last!.outcome == .unavailable && storeArchive.entries.last!.section == nil)
        try await checkClaudeUpgrade(root: root, now: now)
        print("PASS: full snapshots, numeric/source metadata, timestamps, failures, reload, three providers, boundaries, retention, clock rollback, corruption/schema preservation, cap, store integration, Claude upgrade and expiry")
    }

    @MainActor
    static func checkClaudeUpgrade(root: URL, now: Date) async throws {
        let directory = root.appending(path: "upgrade")
        let cache = SectionStateCache(fileURL: directory.appending(path: "seed.json"))
        let history = UsageHistory(directory: directory)
        let file = directory.appending(path: "claude.json")
        let short = now.addingTimeInterval(60)
        let weekly = now.addingTimeInterval(3600)
        let savedAt = now.addingTimeInterval(-120)
        var old = ProviderSection(headlines: [
            SectionHeadline(id: "seven-day", windowLabel: "Weekly", fractionLeft: 0.6, resetsAt: weekly,
                            subMeters: [SectionMeter(id: "fable", label: "Fable", fraction: 0.2)!])!
        ], lastUpdated: savedAt)
        old.historyContext = UsageHistoryContext(source: .claudeEndpoint)
        var logs = ProviderSection(glanceLine: SectionGlanceLine("Sign-in expired", isEstimate: true),
                                   note: .refreshClaudeSignIn, lastUpdated: savedAt)
        logs.historyContext = UsageHistoryContext(source: .claudeLocalLogs)
        cache.store(ProviderSection(lastUpdated: now), for: "codex")
        for legacy in [old, logs, ProviderSection(lastUpdated: now)] {
            cache.store(legacy, for: "claude")
            let launch = UsageStore(providerID: "claude", displayName: "Claude", fetch: { .unavailable }, cache: cache, usesClaudeSnapshots: true)
            precondition(launch.section == nil && launch.lastUpdated == nil)
            precondition(cache.loadSections()["codex"]?.lastUpdated == now)
        }
        let archive = Archive(entries: [logs, old].map {
            UsageHistory.Entry(observedAt: savedAt, trigger: .panelOpen, outcome: .success, section: $0, boundaries: [])
        })
        try JSONEncoder().encode(archive).write(to: file)
        var value = ProviderSection(
            meters: [SectionMeter(id: "five-hour-limit", label: "Short", fraction: 0.2)!,
                     SectionMeter(id: "seven-day-limit", label: "Weekly", fraction: 0.65)!],
            deadlines: [.init(id: "five-hour-reset", label: "Short", date: short),
                        .init(id: "seven-day-reset", label: "Weekly", date: weekly)],
            headlines: [SectionHeadline(id: "five-hour", windowLabel: "Short", fractionLeft: 0.8, resetsAt: short)!,
                        SectionHeadline(id: "seven-day", windowLabel: "Weekly", fractionLeft: 0.35, resetsAt: weekly)!],
            lastUpdated: savedAt)
        value.historyContext = UsageHistoryContext(source: .claudeStatusLine)
        let snapshot = value
        let store = UsageStore(providerID: "claude", displayName: "Claude", fetch: { .populated(snapshot) },
                               cache: cache, history: history, usesClaudeSnapshots: true)
        await store.refresh(trigger: .panelOpen)?.value
        await store.refresh(trigger: .panelOpen)?.value
        let failure = UsageStore(providerID: "claude", displayName: "Claude", fetch: { .unavailable },
                                 cache: cache, history: history, usesClaudeSnapshots: true)
        precondition(failure.section == snapshot)
        await failure.refresh(trigger: .resetDeadline)?.value
        precondition(failure.isStale && failure.error == .updateFailed)
        let active = failure.displaySection(at: short)
        precondition(active?.headlines.map(\.id) == ["seven-day"] && active?.meters.map(\.label) == ["Weekly"])
        precondition(active?.deadlines.map(\.date) == [weekly] && failure.section?.deadlines.count == 2)
        let expired = failure.displaySection(at: weekly)
        precondition(expired?.headlines.isEmpty == true && expired?.meters.isEmpty == true && expired?.deadlines.isEmpty == true)
        precondition(expired?.glanceLine?.text == SectionNote.claudeLimitsUnavailable.text)
        precondition(UsageHistory.boundaries(from: snapshot, to: active!).contains(.windowReset))
        precondition(UsageHistory.boundaries(from: snapshot, to: logs).contains(.sourceChanged))
        await store.refresh(trigger: .panelOpen)?.value
        let saved = try JSONDecoder().decode(Archive.self, from: Data(contentsOf: file))
        precondition(saved.version == 1 && saved.entries.count == 6)
        precondition(saved.entries[0].section == logs && saved.entries[1].section == old)
        precondition(saved.entries[2].boundaries.contains(.sourceChanged))
        precondition(saved.entries[3].boundaries == [.identityUnknown] && saved.entries[3].observedAt > savedAt)
        precondition(saved.entries[4].outcome == .unavailable && saved.entries[4].section == nil)
        precondition(saved.entries[5].boundaries.contains(.refreshFailed) && saved.entries[5].section == snapshot)
    }
}
