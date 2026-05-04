import SwiftUI
import SwiftData

@main
struct SupplementTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            Supplement.self,
            IntakeLog.self,
            SupplementStack.self,
            UserProfile.self
        ])
    }
}
