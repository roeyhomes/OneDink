import SwiftUI

@main
struct MyApp: App {
    @StateObject private var session = SessionManager()
    @StateObject private var feed = FeedStore()
    @StateObject private var tournaments = TournamentsStore()
    @StateObject private var groups = GroupsStore()

    var body: some Scene {
        WindowGroup {
            RootRouterView()
                .environmentObject(session)
                .environmentObject(feed)
                .environmentObject(tournaments)
                .environmentObject(groups)
        }
    }
}
