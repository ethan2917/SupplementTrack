import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Today", systemImage: "house.fill")
                }

            // Placeholder tabs — build these next
            Text("History")
                .tabItem {
                    Label("History", systemImage: "calendar")
                }

            Text("Library")
                .tabItem {
                    Label("Library", systemImage: "list.bullet")
                }

            Text("Profile")
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
    }
}
