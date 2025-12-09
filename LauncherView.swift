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
    @State private var query: String = ""
    @State private var showCategories: Bool = false
    @State private var selectedCategory: CategoryFilter = .all

    // Brand dark green for the title
    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    enum CategoryFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case social = "Social"
        case play = "Play"
        case shop = "Shop"
        case map = "Explore"
        var id: String { rawValue }
    }

    private var tiles: [LauncherTile] {
        baseTiles
            .filter { tile in
                switch selectedCategory {
                case .all: true
                case .social: tile.category == .social
                case .play: tile.category == .play
                case .shop: tile.category == .shop
                case .map: tile.category == .map
                }
            }
            .filter { tile in
                let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                guard !q.isEmpty else { return true }
                return tile.title.lowercased().contains(q)
            }
    }

    // Base tiles (destination, icon, category)
    private let baseTiles: [LauncherTile] = [
        .init(title: "Messages", icon: "bubble.left.and.bubble.right.fill", colorA: .pink, colorB: .purple, category: .social, destination: AnyView(MessagesView())),
        .init(title: "Events", icon: "trophy.fill", colorA: .yellow, colorB: .orange, category: .play, destination: AnyView(EventsView())),
        .init(title: "Groups", icon: "person.3.fill", colorA: .blue, colorB: .indigo, category: .social, destination: AnyView(GroupsView())),
        .init(title: "Courts", icon: "map.fill", colorA: .teal, colorB: .green, category: .map, destination: AnyView(CourtsMapSearchView())),
        .init(title: "Pickle Partner", icon: "person.2.fill", colorA: .pink, colorB: .red, category: .play, destination: AnyView(PicklePartnerChooserView())),
        .init(title: "Marketplace", icon: "cart.fill", colorA: .mint, colorB: .blue, category: .shop, destination: AnyView(DinkMarketplaceView())),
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

                VStack(spacing: 14) {
                    // Search + Actions row
                    HStack(spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)
                            TextField("Search pages", text: $query)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                            if !query.isEmpty {
                                Button {
                                    query = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Clear search")
                            }
                        }
                        .padding(12)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                        Button {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                showCategories.toggle()
                            }
                        } label: {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                                .font(.system(size: 20, weight: .semibold))
                                .padding(10)
                                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Toggle categories")
                    }
                    .padding(.horizontal)

                    if showCategories {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(CategoryFilter.allCases) { cat in
                                    let isOn = selectedCategory == cat
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            selectedCategory = cat
                                        }
                                    } label: {
                                        Text(cat.rawValue)
                                            .font(.subheadline.bold())
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(
                                                Capsule().fill(isOn ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
                                            )
                                            .overlay(
                                                Capsule().stroke(isOn ? Color.accentColor : Color(.systemGray4), lineWidth: 1)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 2)
                        }
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // Adaptive grid
                    ScrollView {
                        VStack(spacing: 12) {
                            let columns = [GridItem(.adaptive(minimum: 160), spacing: 14)]
                            LazyVGrid(columns: columns, spacing: 14) {
                                ForEach(tiles) { tile in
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
                    }
                }
                .padding(.top, 8)
            }
            .navigationTitle("Explore Pages")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("pickle")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("Pickle")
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
