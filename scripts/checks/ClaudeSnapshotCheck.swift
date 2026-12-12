import Foundation
@main
enum ClaudeSnapshotCheck {
    static func main() async {
        do {
            try await SnapshotFixtures().selection()
            try await SnapshotFixtures().bounds()
            try await SnapshotFixtures().fileSafety()
            print("Claude snapshot selection, validation and file safety passed")
        } catch {
            print("Snapshot check failed", error)
            exit(1)
        }
    }
}
