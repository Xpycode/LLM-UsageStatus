import Combine
import Foundation

/// Owns one provider's section state: the last populated values, loading
/// progress, and pre-approved failure copy. One store serves one provider;
/// composing stores into the multi-section panel happens at a higher level.
@MainActor
final class UsageStore: ObservableObject {
    @Published private(set) var section: ProviderSection?
    @Published private(set) var loading = false
    @Published private(set) var error: SectionFailureMessage?
    @Published private(set) var lastUpdated: Date?
    /// A failed or not-detected refresh makes retained data stale until a fetch succeeds.
    @Published private(set) var isStale = false
    /// The provider's CLI or sign-in was absent at the latest refresh.
    @Published private(set) var isNotDetected = false
    /// An earlier file, never evidence of a current Claude account or measurement.
    @Published private(set) var showingPreviousLimits = false
    private var generation = 0
    private var refreshTask: Task<Void, Never>?

    /// Immutable identity for composition and section headers.
    let providerID: String
    let displayName: String

    private let fetch: @Sendable () async -> ProviderSectionState
    /// Optional last-known-state persistence; populated sections are written
    /// to it and seed the store at init. The composition root wires one in;
    /// unit tests run without it or on an injected file.
    private let history: UsageHistory?
    private let cache: SectionStateCache?
    private let usesClaudeSnapshots: Bool

    convenience init(provider: any Provider, cache: SectionStateCache? = nil, history: UsageHistory? = nil,
                     usesClaudeSnapshots: Bool = false) {
        self.init(providerID: provider.id, displayName: provider.displayName, fetch: { await provider.refresh() },
                  cache: cache, history: history, usesClaudeSnapshots: usesClaudeSnapshots)
    }

    init(providerID: String, displayName: String, fetch: @escaping @Sendable () async -> ProviderSectionState,
         cache: SectionStateCache? = nil, history: UsageHistory? = nil, usesClaudeSnapshots: Bool = false) {
        self.usesClaudeSnapshots = usesClaudeSnapshots && providerID == "claude"
        self.providerID = providerID
        self.displayName = displayName
        self.fetch = fetch
        self.history = history
        self.cache = cache
        seedFromCache()
    }

    /// Last-known values from a previous run: shown immediately, replaced by
    /// the first successful refresh and marked stale (not silently wrong) if
    /// that refresh fails.
    private func seedFromCache() {
        guard let cache, let cached = cache.loadSections()[providerID] else { return }
        if usesClaudeSnapshots {
            // Old local summaries also embedded sign-in advice in their glance text.
            switch cached.historyContext?.source {
            case .claudeStatusLine:
                section = cached.forDisplay(at: Date())
                showingPreviousLimits = section?.headlines.isEmpty == false
            case .claudeLocalLogs where cached.note == .claudeLimitsUnavailable:
                section = cached
            default:
                return
            }
        } else {
            section = cached
        }
        lastUpdated = cached.lastUpdated
    }

    func displaySection(at now: Date) -> ProviderSection? {
        section?.forDisplay(at: now)
    }

    /// Turning Claude off is an explicit way to forget a previous account's
    /// readings. An in-flight scan must not restore them after the toggle.
    func clearClaudeOnDisable() {
        guard usesClaudeSnapshots else { return }
        generation += 1
        refreshTask?.cancel()
        refreshTask = nil
        loading = false
        section = nil
        lastUpdated = nil
        showingPreviousLimits = false
        isStale = false
        isNotDetected = false
        error = nil
        cache?.store(nil, for: providerID)
    }

    /// Returns nil when a refresh is already in flight. The returned task can be
    /// awaited by callers that need completion; ordinary UI actions can ignore it.
    @discardableResult
    func refresh(trigger: UsageRefreshTrigger = .manual) -> Task<Void, Never>? {
        guard !loading else { return nil }
        let started = generation
        loading = true
        if usesClaudeSnapshots, section?.historyContext?.source == .claudeStatusLine,
           section?.headlines.isEmpty == false {
            showingPreviousLimits = true
        }

        let task = Task {
            defer {
                // Re-enabling can start a new refresh before the old one unwinds.
                if started == generation {
                    refreshTask = nil
                    loading = false
                }
            }
            guard !Task.isCancelled, started == generation else { return }
            let result = await fetch()
            guard !Task.isCancelled, started == generation else { return }
            let observedAt = Date()
            switch result {
            case .populated(let updated), .noActiveLimits(let updated):
                // A valid partial snapshot replaces the whole previous one.
                // Never merge sessions or move the saved time forward on an empty write.
                if case .noActiveLimits = result, usesClaudeSnapshots,
                   let previous = section, previous.historyContext?.source == .claudeStatusLine,
                   previous.lastUpdated <= observedAt,
                   !previous.forDisplay(at: observedAt).headlines.isEmpty {
                    showingPreviousLimits = true
                } else {
                    showingPreviousLimits = false
                    section = updated
                    lastUpdated = updated.lastUpdated
                    cache?.store(updated, for: providerID)
                }
                error = nil
                isStale = false
                isNotDetected = false
            case .notDetected:
                // A missing Claude installation invalidates the previous snapshot.
                if usesClaudeSnapshots, section != nil {
                    section = nil
                    lastUpdated = nil
                    showingPreviousLimits = false
                    cache?.store(nil, for: providerID)
                }
                isNotDetected = true
                isStale = section != nil
                error = nil
            case .unavailable:
                // The fetch closure cannot throw and providers never surface raw
                // errors; publish pre-approved copy only. Prior values remain.
                error = section == nil ? .loadFailed : .updateFailed
                isStale = section != nil
                isNotDetected = false
            }
            await history?.record(providerID: providerID, state: result, trigger: trigger, observedAt: observedAt)
        }
        refreshTask = task
        return task
    }
}
