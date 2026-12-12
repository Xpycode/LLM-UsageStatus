import Foundation

@main
enum ClaudeProviderCheck {
    static func main() async {
        do {
            try await ClaudeProviderFixtures().fallback()
            try await ClaudeProviderFixtures().restart()
            print("Claude provider fallback, disabled selection, restart, expiry and recovery passed")
        } catch {
            print("Claude provider check failed", error)
            exit(1)
        }
    }
}
