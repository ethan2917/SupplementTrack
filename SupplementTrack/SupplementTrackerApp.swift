import SwiftUI
import SwiftData

@main
struct SupplementTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Supplement.self, IntakeLog.self])
    }
}
