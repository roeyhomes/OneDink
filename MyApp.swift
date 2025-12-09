import SwiftUI

@main
struct MyApp: App {
    @StateObject private var session = SessionManager()
    @StateObject private var feed = FeedStore()

    var body: some Scene {
        WindowGroup {
            RootRouterView()
                .environmentObject(session)
                .environmentObject(feed)
        }
    }
}
