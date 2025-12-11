import SwiftUI

// RootRouterView decides whether to show Auth or Main.
struct RootRouterView: View {
    @EnvironmentObject private var session: SessionManager

    var body: some View {
        Group {
            // Always show the main tabs so the first page is the feed (HomeView)
            MainTabView()
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab: Tab = .home

    // Brand dark green used across the app
    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    enum Tab: Hashable {
        case home, groups, events, shop, profile

        var icon: String {
            switch self {
            case .home: return "house"
            case .groups: return "calendar"             // changed from "list.bullet" to calendar icon
            case .events: return "trophy"               // changed from "calendar.badge.clock" to trophy icon
            case .shop: return "storefront"                // changed from "cart" to market icon
            case .profile: return "person.crop.circle"
            }
        }

        var filledIcon: String {
            switch self {
            case .home: return "house.fill"
            case .groups: return "calendar"             // changed from "list.bullet" to calendar icon; no filled variant
            case .events: return "trophy.fill"          // changed from "calendar.badge.clock" to trophy.fill
            case .shop: return "storefront.fill"           // changed from "cart.fill" to market icon
            case .profile: return "person.crop.circle.fill"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Content switcher
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .groups:
                    GroupsView()
                case .events:
                    EventsView()
                case .shop:
                    DinkMarketplaceView()
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(edges: .bottom)

            // Custom Facebook-like bottom bar
            VStack(spacing: 0) {
                Divider() // thin top divider like Facebook
                HStack {
                    tabButton(.home)
                    Spacer()
                    tabButton(.groups)
                    Spacer()
                    tabButton(.events)
                    Spacer()
                    tabButton(.shop)
                    Spacer()
                    tabButton(.profile)
                }
                .padding(.horizontal, 22)
                .padding(.top, 15)   // compact top padding
                .padding(.bottom, -20) // compact bottom padding
                .background(Color(.systemBackground))
            }
            // Keep the bar flush with the bottom safe area
            .ignoresSafeArea(edges: .bottom)
        }
        // Keep global tint for other UI; the bar uses explicit colors
        .tint(brandDarkGreen)
        // Add a tiny inset so the feed sits just a bit above the bar icons
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 6)
        }
        // Disable implicit animation when the selection changes programmatically
        .transaction { tx in
            tx.disablesAnimations = true
        }
    }

    // MARK: - Tab Button

    @ViewBuilder
    private func tabButton(_ tab: Tab) -> some View {
        let isSelected = selectedTab == tab
        // Make both selected and unselected icons black
        let selectedColor: Color = .black
        let unselectedColor: Color = .black

        Button {
            withTransaction(.init(animation: nil)) {
                selectedTab = tab
            }
        } label: {
            Image(systemName: isSelected ? tab.filledIcon : tab.icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(isSelected ? selectedColor : unselectedColor)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .accessibilityLabel(accessibilityLabel(for: tab))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
        .buttonStyle(.plain)
    }

    private func accessibilityLabel(for tab: Tab) -> String {
        switch tab {
        case .home: return "Home"
        case .groups: return "Groups"
        case .events: return "Events"
        case .shop: return "Shop"
        case .profile: return "Profile"
        }
    }
}
