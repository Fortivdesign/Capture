import SwiftUI
import SwiftData

@main
struct CaptureApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: Trip.self, Photo.self, Friend.self)
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .tint(Theme.accent)
        }
        .modelContainer(container)
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            TripsListView()
                .tabItem {
                    Label("Resor", systemImage: "airplane")
                }
            FriendsListView()
                .tabItem {
                    Label("Vänner", systemImage: "person.2.fill")
                }
        }
    }
}
