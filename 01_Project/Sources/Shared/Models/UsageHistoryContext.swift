import Foundation

/// Numeric facts alongside the display snapshot. Never parse localized display strings.
struct UsageHistoryContext: Codable, Equatable, Sendable {
    enum Source: String, Codable, Sendable {
        case codexEndpoint, claudeEndpoint, claudeStatusLine, claudeLocalLogs, vibeLocalLogs
    }
    struct Metric: Codable, Equatable, Sendable {
        enum Kind: String, Codable, Sendable {
            case balance, cumulative, rollingWindow, inventory, configuration
        }
        let id: String
        let value: Decimal
        let unit: String
        let kind: Kind
        var isEstimate = false
        var windowSeconds: TimeInterval? = nil
    }
    let source: Source
    /// Hash of a stable provider account identifier when available. Nil means unknown,
    /// not a shared account; endpoint comparisons must not assume identity in that case.
    var accountScope: String? = nil
    var metrics: [Metric] = []
}

enum UsageRefreshTrigger: String, Codable, Sendable {
    case panelOpen, resetDeadline, providerEnabled, settingsChanged, manual
}
