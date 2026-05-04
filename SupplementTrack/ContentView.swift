import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Today", systemImage: "house.fill")
                }
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "calendar")
                }
            LibraryView()
                .tabItem {
                    Label("Library", systemImage: "list.bullet")
                }
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
    }
}
