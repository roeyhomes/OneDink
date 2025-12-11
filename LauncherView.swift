import SwiftUI
import UserNotifications
import CoreLocation

enum LauncherCategory {
    case social, play, shop, map
}

struct LauncherTile: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let colorA: Color
    let colorB: Color
    let category: LauncherCategory
    let destination: AnyView
}

struct AllPagesLauncher: View {
    @Binding var isPresented: Bool

    // Brand dark green for the title
    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    // Base tiles (destination, icon, category)
    private let baseTiles: [LauncherTile] = [
        .init(title: "Messages", icon: "bubble.left.and.bubble.right.fill", colorA: .pink, colorB: .purple, category: .social, destination: AnyView(MessagesView())),
        .init(title: "Events", icon: "calendar", colorA: .yellow, colorB: .orange, category: .play, destination: AnyView(EventsView())),
        .init(title: "My Events", icon: "list.bullet", colorA: .blue, colorB: .indigo, category: .social, destination: AnyView(GroupsView())),
        .init(title: "Courts", icon: "map.fill", colorA: .teal, colorB: .green, category: .map, destination: AnyView(CourtsMapSearchView())),
        .init(title: "Pickle Partner", icon: "person.2.fill", colorA: .pink, colorB: .red, category: .play, destination: AnyView(PicklePartnerChooserView())),
        .init(title: "Marketplace", icon: "storefront.fill", colorA: .mint, colorB: .blue, category: .shop, destination: AnyView(DinkMarketplaceView())),
        .init(title: "Profile", icon: "person.crop.circle.fill", colorA: .purple, colorB: .blue, category: .social, destination: AnyView(ProfileView())),
        .init(title: "Saved Posts", icon: "bookmark.fill", colorA: .gray.opacity(0.7), colorB: .mint, category: .social, destination: AnyView(SavedPostsView())),
        .init(title: "Settings", icon: "gearshape.fill", colorA: .gray.opacity(0.6), colorB: .mint, category: .social, destination: AnyView(SettingsHome()))
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [.yellow.opacity(0.20), .blue.opacity(0.20)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                RadialGradient(colors: [.blue.opacity(0.12), .clear],
                               center: .topTrailing, startRadius: 20, endRadius: 600)
                    .ignoresSafeArea()
                RadialGradient(colors: [.yellow.opacity(0.12), .clear],
                               center: .bottomLeading, startRadius: 20, endRadius: 600)
                    .ignoresSafeArea()

                // Only the grid of tiles, no search/filters
                ScrollView {
                    VStack(spacing: 12) {
                        let columns = [GridItem(.adaptive(minimum: 160), spacing: 14)]
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(baseTiles) { tile in
                                NavigationLink {
                                    tile.destination
                                } label: {
                                    ColorfulLauncherCard(tile: tile)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                                        .stroke(Color.black.opacity(0.05), lineWidth: 1)
                                )
                                .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 10)
                        )
                        .padding(.horizontal)
                        .padding(.bottom, 24)
                        .padding(.top, 6)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Explore Pages")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("OneDink")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("OneDink")
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 20, weight: .bold))
                    }
                    .accessibilityLabel("Close")
                }
            }
        }
    }
}

struct ColorfulLauncherCard: View {
    let tile: LauncherTile
    @State private var pressed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(LinearGradient(colors: [tile.colorA, tile.colorB], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.white.opacity(0.06))
                    )
                Image(systemName: tile.icon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
            }
            .frame(height: 80)

            Text(tile.title)
                .font(.headline)
                .foregroundColor(.primary)

            Text("Open")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.thinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.black.opacity(0.06), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 6)
        .scaleEffect(pressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.22, dampingFraction: 0.85), value: pressed)
        .onLongPressGesture(minimumDuration: 0.2, pressing: { isPressing in
            pressed = isPressing
        }, perform: {})
        .accessibilityElement(children: .combine)
        .accessibilityLabel(tile.title)
    }
}
