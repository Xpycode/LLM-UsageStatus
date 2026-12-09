import Foundation
import CryptoKit
import os

/// Local balance observations, not a billing ledger. Never stores credentials or raw account IDs.
actor CodexCreditHistory {
    struct Sample: Codable, Sendable {
        let date: Date
        let balance: Decimal
    }
    private struct History: Codable {
        var accountScope: String
        var samples: [Sample]
    }
    struct Estimate: Equatable {
        let spent: Decimal
        let coveredSeconds: TimeInterval
    }
    private let fileURL: URL
    private static let logger = Logger(subsystem: "com.sim.LLM-UsageStatus", category: "CreditHistory")

    init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appending(path: "LLM-UsageStatus/codex-credit-history.json")
    }

    func record(_ snapshot: UsageSnapshot, accountID: String) -> [SectionRow] {
        let scope = SHA256.hash(data: Data(accountID.utf8)).map { String(format: "%02x", $0) }.joined()
        var history = History(accountScope: scope, samples: [])
        do {
            let saved = try JSONDecoder().decode(History.self, from: Data(contentsOf: fileURL))
            if saved.accountScope == scope { history = saved }
        } catch {
            if (error as NSError).code != NSFileReadNoSuchFileError {
                Self.logger.error("Credit history unavailable; starting new observations")
            }
        }
        guard case .available(let balance) = snapshot.credits, balance >= 0 else {
            history.samples = []
            save(history)
            return [SectionRow(id: "credit-spending", label: "Credit spending", value: "Unavailable")]
        }
        let date = snapshot.fetchedAt
        if let last = history.samples.last, date <= last.date { history.samples = [] }
        history.samples.append(Sample(date: date, balance: balance))
        history.samples = history.samples.filter { $0.date >= date.addingTimeInterval(-30 * 86_400) }
        if history.samples.count > 10_000 { history.samples.removeFirst(history.samples.count - 10_000) }
        save(history)
        return Self.rows(samples: history.samples, now: date)
    }

    private func save(_ history: History) {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(history).write(to: fileURL, options: .atomic)
        } catch {
            Self.logger.error("Could not save credit observations")
        }
    }

    /// Spread drops uniformly across each interval; omit increases and gaps over a day.
    nonisolated static func estimate(samples: [Sample], now: Date, window: TimeInterval) -> Estimate {
        var spent: Decimal = 0
        var covered: TimeInterval = 0
        let start = now.addingTimeInterval(-window)
        for (previous, current) in zip(samples, samples.dropFirst()) {
            let duration = current.date.timeIntervalSince(previous.date)
            guard duration > 0, duration <= 86_400, current.balance <= previous.balance else { continue }
            let overlap = min(current.date, now).timeIntervalSince(max(previous.date, start))
            guard overlap > 0 else { continue }
            spent += (previous.balance - current.balance) * Decimal(overlap / duration)
            covered += overlap
        }
        return Estimate(spent: spent, coveredSeconds: covered)
    }

    nonisolated static func rows(samples: [Sample], now: Date) -> [SectionRow] {
        let rows = [("hour", "Credits spent · last hour", 3_600.0),
                    ("day", "Credits spent · last 24 hours", 86_400.0)].map { id, label, window in
            let result = estimate(samples: samples, now: now, window: window)
            let value: String
            if result.coveredSeconds <= 0 {
                value = "Collecting observations…"
            } else {
                let amount = result.spent.formatted(.number.precision(.fractionLength(0...2)))
                let coverage = result.coveredSeconds < window - 1
                    ? " · \(max(1, Int(result.coveredSeconds / 60))) min observed" : ""
                value = "≈ \(amount)\(coverage)"
            }
            return SectionRow(id: "credit-spent-\(id)", label: label, value: value, isEstimate: true)
        }
        return rows + [SectionRow(id: "credit-observations", label: "Spending estimates",
                                 value: "Balance changes between refreshes; top-ups can hide spending.")]
    }
}
