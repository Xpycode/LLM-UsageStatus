import Foundation

// Headless check: compile with UsageSnapshot, ProviderModels and CodexCreditHistory.
@main struct CodexCreditHistoryCheck {
    static func main() async throws {
        let now = Date(timeIntervalSinceReferenceDate: 800_000_000)
        func sample(_ ago: Double, _ balance: Decimal) -> CodexCreditHistory.Sample {
            .init(date: now.addingTimeInterval(-ago), balance: balance)
        }
        let samples = [sample(7200, 1000), sample(3600, 880), sample(0, 760)]
        let hour = CodexCreditHistory.estimate(samples: samples, now: now, window: 3600)
        precondition(hour.spent == 120 && hour.coveredSeconds == 3600)
        let day = CodexCreditHistory.estimate(samples: samples, now: now, window: 86400)
        precondition(day.spent == 240 && day.coveredSeconds == 7200)
        let boundary = CodexCreditHistory.estimate(samples: [sample(7200, 1000), sample(0, 760)], now: now, window: 3600)
        precondition(boundary.spent == 120)
        let topUp = CodexCreditHistory.estimate(samples: [sample(3600, 100), sample(0, 200)], now: now, window: 3600)
        precondition(topUp.spent == 0 && topUp.coveredSeconds == 0)
        let gap = CodexCreditHistory.estimate(samples: [sample(90000, 1000), sample(0, 760)], now: now, window: 86400)
        precondition(gap.coveredSeconds == 0)
        let empty = CodexCreditHistory.rows(samples: [sample(0, 100)], now: now)
        precondition(empty[0].value == "Collecting observations…")
        let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { do { try FileManager.default.removeItem(at: root) } catch { fatalError("Cleanup failed") } }
        let file = root.appending(path: "history.json")
        func snapshot(_ ago: Double, _ balance: Decimal) -> UsageSnapshot {
            .init(weekly: nil, fiveHour: nil, credits: .available(balance), resets: .init(availableCount: nil), fetchedAt: now.addingTimeInterval(-ago))
        }
        _ = await CodexCreditHistory(fileURL: file).record(snapshot(3600, 1000), accountID: "synthetic-account-a")
        let reloaded = await CodexCreditHistory(fileURL: file).record(snapshot(0, 880), accountID: "synthetic-account-a")
        precondition(reloaded[0].value.contains("120"))
        let switched = await CodexCreditHistory(fileURL: file).record(snapshot(0, 100), accountID: "synthetic-account-b")
        precondition(switched[0].value == "Collecting observations…")
        let saved = try String(contentsOf: file, encoding: .utf8)
        precondition(!saved.contains("synthetic-account"))
        try Data("broken".utf8).write(to: file)
        let recovered = await CodexCreditHistory(fileURL: file).record(snapshot(0, 100), accountID: "synthetic-account-b")
        precondition(recovered[0].value == "Collecting observations…")
        print("PASS: rolling windows, partial coverage, boundary interpolation, top-ups, long gaps, warm-up, persistence, account isolation, corrupt-file recovery")
    }
}
