import Foundation

@main
enum ClaudeProviderCheck {
    static func main() async {
        do {
            try await ClaudeProviderFixtures().fallback()
            try await ClaudeProviderFixtures().restart()
            try await ClaudeProviderFixtures().competingSessions()
            try await ClaudeProviderFixtures().disableDuringScan()
            print("Claude fallback, disable during scan, restart, competing sessions, expiry and recovery passed")
        } catch {
            print("Claude provider check failed", error)
            exit(1)
        }
    }
}
