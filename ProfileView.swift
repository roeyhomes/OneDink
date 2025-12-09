import SwiftUI

// Keep existing models where helpful, and add a simple Post model for the grid
struct ProfilePost: Identifiable, Hashable {
    let id = UUID()
    let color: Color
    static let sample: [ProfilePost] = (0..<18).map { _ in
        [Color.blue, .green, .orange, .purple, .pink, .teal, .mint, .indigo, .cyan].randomElement()!
    }.map { ProfilePost(color: $0) }
}

// Reuse your existing models with slight renames for clarity
enum ProfileSection: String, CaseIterable {
    case posts = "Posts"
    case matches = "Matches"
    case tags = "Tags"
}

struct ProResult: Identifiable, Hashable {
    let id = UUID()
    let event: String
    let opponent: String
    let score: String
    let round: String
    let surface: String
    let date: String
    let isWin: Bool

    static let sample: [ProResult] = [
        .init(event: "US Open Pickleball", opponent: "R. Smith", score: "11-7, 11-9", round: "Final", surface: "Hard", date: "Apr 28", isWin: true),
        .init(event: "Desert Classic", opponent: "J. Lee", score: "6-11, 11-6, 11-8", round: "Semi", surface: "Hard", date: "Apr 14", isWin: true),
        .init(event: "Miami Open", opponent: "A. Patel", score: "10-12, 10-12", round: "Quarter", surface: "Hard", date: "Mar 31", isWin: false),
        .init(event: "Bay Area Open", opponent: "K. Nguyen", score: "11-9, 7-11, 11-7", round: "R16", surface: "Hard", date: "Mar 12", isWin: true),
        .init(event: "SoCal Slam", opponent: "M. Diaz", score: "6-11, 9-11", round: "R32", surface: "Hard", date: "Feb 21", isWin: false)
    ]
}

struct MediaItem: Identifiable, Hashable {
    let id = UUID()
    let color: Color
    static let sample: [MediaItem] = [
        .init(color: .blue), .init(color: .green), .init(color: .orange),
        .init(color: .purple), .init(color: .pink), .init(color: .teal),
        .init(color: .indigo), .init(color: .mint), .init(color: .cyan)
    ]
}

struct PlayerProfile {
    var username: String
    var verified: Bool
    var bio: String
    var duprSingles: String
    var followers: Int
    var following: Int
    var postsCount: Int

    static let sample = PlayerProfile(
        username: "alexjohnson",
        verified: true,
        bio: "Pro pickleball athlete • Soft hands at the kitchen • 2024 US Open Champ",
        duprSingles: "5.8",
        followers: 12400,
        following: 312,
        postsCount: 86
    )
}

struct ProfileView: View {
    @State private var section: ProfileSection = .posts
    @State private var showLauncher = false
    @State private var showMessages = false

    @State private var profile = PlayerProfile.sample
    @State private var posts: [ProfilePost] = ProfilePost.sample
    @State private var matches: [ProResult] = ProResult.sample
    @State private var media: [MediaItem] = MediaItem.sample

    // Lightweight user model for Followers/Following lists
    struct LocalUser: Identifiable, Hashable {
        let id = UUID()
        let name: String
        let color: Color
        var verified: Bool = false
    }

    private let sampleFollowers: [LocalUser] = [
        .init(name: "Jamie", color: .pink, verified: true),
        .init(name: "Taylor", color: .green),
        .init(name: "Riley", color: .orange),
        .init(name: "Sam", color: .purple),
        .init(name: "Avery", color: .mint),
        .init(name: "Quinn", color: .teal)
    ]

    private let sampleFollowing: [LocalUser] = [
        .init(name: "Jordan", color: .indigo),
        .init(name: "Casey", color: .blue),
        .init(name: "Morgan", color: .cyan),
        .init(name: "Alex", color: .blue, verified: true),
        .init(name: "Pat", color: .gray),
        .init(name: "Drew", color: .brown)
    ]

    // Navigation path routing (iOS 16+ compatible)
    enum ProfileRoute: Hashable {
        case edit
        case post(ProfilePost)
        case match(ProResult)
        case media(MediaItem)
        case followers
        case following
    }
    // Use a strongly-typed path to avoid Decodable inference
    @State private var path: [ProfileRoute] = []

    // System ShareSheet (still used from inside the custom sheet)
    @State private var shareItems: [Any] = []
    @State private var showShare = false

    // Custom share sheet for profile
    @State private var showProfileShareSheet = false

    // Quick share pre-sheet (present from root, not nested)
    @State private var showQuickShareSheet = false

    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 12) {
                    header
                        .padding(.top, 12) // Added a little more space below the toolbar/launcher

                    // Full-width segment bar (Instagram-like)
                    FullWidthSegmentBar(selection: $section)
                        .padding(.top, 4)

                    switch section {
                    case .posts:
                        postsGrid
                    case .matches:
                        matchesList
                    case .tags:
                        mediaGrid
                    }
                }
                .padding(.bottom, 24)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("pickle")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("Pickle")
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showLauncher = true
                    } label: {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .accessibilityLabel("Explore Pages")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showMessages = true
                    } label: {
                        Image(systemName: "paperplane")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .accessibilityLabel("Messages")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(profile.username)
            .background(Color(.systemGroupedBackground))
            .fullScreenCover(isPresented: $showLauncher) {
                AllPagesLauncher(isPresented: $showLauncher)
            }
            .navigationDestination(isPresented: $showMessages) {
                MessagesView()
            }
            // iOS 16-friendly typed destination router
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .edit:
                    EditProfileView(profile: $profile)
                case .post(let post):
                    ProfilePostDetailView(post: post)
                case .match(let result):
                    MatchDetailView(result: result)
                case .media(let item):
                    MediaItemDetailView(item: item)
                case .followers:
                    FollowersFollowingListView(
                        mode: .followers,
                        users: sampleFollowers
                    )
                    .navigationTitle("Followers")
                    .navigationBarTitleDisplayMode(.inline)
                case .following:
                    FollowersFollowingListView(
                        mode: .following,
                        users: sampleFollowing
                    )
                    .navigationTitle("Following")
                    .navigationBarTitleDisplayMode(.inline)
                }
            }
            // System share sheet (invoked from QuickShareSheet)
            .sheet(isPresented: $showShare) {
                ShareSheet(activityItems: shareItems)
            }
            // Custom Instagram-like share sheet for profile
            .sheet(isPresented: $showProfileShareSheet) {
                ProfileShareSheet(
                    username: profile.username,
                    verified: profile.verified,
                    bio: profile.bio,
                    onCopyLink: {
                        #if os(iOS)
                        UIPasteboard.general.string = "https://example.com/@\(profile.username)"
                        #endif
                    },
                    onShareSystem: {
                        // Close the profile share sheet and then show QuickShare as a separate sheet
                        showProfileShareSheet = false
                        DispatchQueue.main.async {
                            showQuickShareSheet = true
                        }
                    },
                    onSend: {
                        showProfileShareSheet = false
                    }
                )
                .background(Color.white.ignoresSafeArea())
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
            // Present the quick share pre-sheet FROM ROOT, not nested.
            .sheet(isPresented: $showQuickShareSheet) {
                QuickShareSheet(
                    title: "@\(profile.username)",
                    subtitle: "DUPR \(profile.duprSingles)",
                    onMessages: {
                        shareItems = [
                            "@\(profile.username) • DUPR \(profile.duprSingles)\n\(profile.bio)",
                            URL(string: "https://example.com/@\(profile.username)")!
                        ]
                        showShare = true
                    },
                    onMail: {
                        shareItems = [
                            "@\(profile.username) • DUPR \(profile.duprSingles)\n\(profile.bio)",
                            URL(string: "https://example.com/@\(profile.username)")!
                        ]
                        showShare = true
                    },
                    onCopyLink: {
                        #if os(iOS)
                        UIPasteboard.general.string = "https://example.com/@\(profile.username)"
                        #endif
                    },
                    onMore: {
                        shareItems = [
                            "@\(profile.username) • DUPR \(profile.duprSingles)\n\(profile.bio)",
                            URL(string: "https://example.com/@\(profile.username)")!
                        ]
                        showShare = true
                    }
                )
                .background(Color.white.ignoresSafeArea())
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 14) {
                // Left: Avatar
                PaddleAvatar(
                    size: 86,
                    fill: LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing),
                    ringColor: nil,
                    ringLineWidth: 0
                ) {
                    Text(String(profile.username.prefix(1)).uppercased())
                        .font(.title2).bold()
                        .foregroundColor(.white)
                }

                // Right: Name, stats, bio
                VStack(alignment: .leading, spacing: 10) { // increased spacing (was 6)
                    HStack(spacing: 8) {
                        Text(profile.username)
                            .font(.headline)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        if profile.verified {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.blue)
                        }
                        Spacer(minLength: 8)
                        // Use the original style, slightly larger, compact to fit one line
                        duprChip(profile.duprSingles)
                            .fixedSize() // prevent wrapping inside the chip
                    }

                    HStack(spacing: 18) {
                        statColumn(value: profile.postsCount, label: "Posts")
                        tappableStatColumn(value: profile.followers, label: "Followers") {
                            path.append(.followers)
                        }
                        tappableStatColumn(value: profile.following, label: "Following") {
                            path.append(.following)
                        }
                    }
                    .padding(.top, 2) // add a little extra separation from username row

                    Text(profile.bio)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(3) // was 2
                }
            }
            .padding(.horizontal)

            // Removed the separate DUPR chip row here (moved next to username)

            // Line 2 under that: rounded chips + share + edit
            HStack(spacing: 9) {
                RoundedChip(text: "👋 right")
                RoundedChip(text: "36")
                RoundedChip(text: "5'10\"")

                Spacer()

                Button {
                    showProfileShareSheet = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.subheadline.bold())
                        .frame(width: 40, height: 40)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemGroupedBackground)))
                }
                .buttonStyle(.plain)

                Button {
                    path.append(.edit)
                } label: {
                    Text("Edit")
                        .font(.subheadline.bold())
                        .frame(width: 56, height: 40)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemGroupedBackground)))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
        }
    }

    private func statColumn(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text(compactNumber(value))
                .font(.subheadline).bold()
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value) \(label)")
    }

    private func tappableStatColumn(value: Int, label: String, onTap: @escaping () -> Void) -> some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                Text(compactNumber(value))
                    .font(.subheadline).bold()
                    .foregroundColor(.primary)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(value) \(label)")
    }

    private func duprChip(_ value: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "chart.bar.fill")
                .font(.caption.bold())
            // Prevent internal wrapping and keep it compact
            Text("DUPR \(value)")
                .font(.callout).bold()
                .lineLimit(1)
                .minimumScaleFactor(0.9)
        }
        .foregroundColor(.blue)
        .padding(.horizontal, 8) // slightly tighter to help fit one line
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.blue.opacity(0.12)))
        .contentShape(Capsule())
    }

    private func compactNumber(_ v: Int) -> String {
        if v >= 10_000 {
            return "\(v / 1000)k"
        } else if v >= 1000 {
            let k = Double(v) / 1000.0
            return String(format: "%.1fk", k)
        }
        return "\(v)"
    }

    // MARK: - Rounded Chip

    private struct RoundedChip: View {
        let text: String
        var body: some View {
            Text(text)
                .font(.subheadline.bold())
                .foregroundColor(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(Color(.secondarySystemGroupedBackground))
                )
        }
    }

    // MARK: - Sections

    private var postsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 2) {
            ForEach(posts) { post in
                Button {
                    path.append(.post(post))
                } label: {
                    Rectangle()
                        .fill(post.color.gradient)
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.white.opacity(0.85))
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 1)
    }

    private var matchesList: some View {
        VStack(spacing: 12) {
            ForEach(matches) { m in
                Button {
                    path.append(.match(m))
                } label: {
                    MatchRow(result: m)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }

    private var mediaGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 2) {
            ForEach(media) { item in
                Button {
                    path.append(.media(item))
                } label: {
                    Rectangle()
                        .fill(item.color.gradient)
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(
                            Image(systemName: "play.rectangle.fill")
                                .foregroundColor(.white.opacity(0.85))
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 1)
    }
}

// MARK: - Rows

private struct MatchRow: View {
    let result: ProResult

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill((result.isWin ? Color.green : Color.red).opacity(0.18))
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: result.isWin ? "checkmark" : "xmark")
                        .font(.headline).bold()
                        .foregroundColor(result.isWin ? .green : .red)
                )

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(result.event)
                        .font(.subheadline).bold()
                        .lineLimit(1)
                    Spacer()
                    Text(result.date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Text("vs \(result.opponent) • \(result.round) • \(result.surface)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                Text(result.score)
                    .font(.footnote).bold()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
        .contentShape(Rectangle())
    }
}

// MARK: - Followers/Following List

private struct FollowersFollowingListView: View {
    enum Mode { case followers, following }

    let mode: Mode
    let users: [ProfileView.LocalUser]

    @State private var search: String = ""

    var body: some View {
        List {
            ForEach(filteredUsers) { user in
                HStack(spacing: 12) {
                    Circle()
                        .fill(user.color.gradient)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Text(String(user.name.prefix(1)).uppercased())
                                .font(.subheadline).bold()
                                .foregroundColor(.white)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(user.name)
                                .font(.subheadline).bold()
                                .lineLimit(1)
                            if user.verified {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        Text(mode == .followers ? "Follower" : "Following")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Button(mode == .followers ? "Follow" : "Following") {}
                        .buttonStyle(.bordered)
                        .font(.caption)
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.plain)
        .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .automatic), prompt: mode == .followers ? "Search followers" : "Search following")
    }

    private var filteredUsers: [ProfileView.LocalUser] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return users }
        return users.filter { $0.name.lowercased().contains(q) }
    }
}

// MARK: - Full-width Instagram-like segment bar

private struct FullWidthSegmentBar: View {
    @Binding var selection: ProfileSection

    private let tabs: [ProfileSection] = [.posts, .matches, .tags]

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 0) {
                ForEach(tabs, id: \.self) { tab in
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selection = tab
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Text(tab.rawValue.uppercased())
                                .font(.caption.bold())
                                .foregroundColor(selection == tab ? .primary : .secondary)
                                .frame(maxWidth: .infinity)
                            Rectangle()
                                .fill(selection == tab ? Color.primary : .clear)
                                .frame(height: 2)
                                .padding(.horizontal, 24)
                        }
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(Color(.systemBackground))
            Divider()
        }
        .background(Color(.systemBackground))
    }
}

// MARK: - Profile Share Sheet (Instagram-like)

private struct ProfileShareSheet: View {
    let username: String
    let verified: Bool
    let bio: String
    var onCopyLink: () -> Void
    var onShareSystem: () -> Void
    var onSend: () -> Void

    @State private var search: String = ""
    @State private var selected: Set<UUID> = []

    private struct Recipient: Identifiable, Hashable {
        let id = UUID()
        let name: String
        let color: Color
        var verified: Bool = false
    }

    private let suggested: [Recipient] = [
        .init(name: "Alex", color: .blue, verified: true),
        .init(name: "Jamie", color: .pink),
        .init(name: "Taylor", color: .green),
        .init(name: "Riley", color: .orange),
        .init(name: "Sam", color: .purple),
        .init(name: "Avery", color: .mint)
    ]

    private let recents: [Recipient] = [
        .init(name: "Quinn", color: .teal),
        .init(name: "Jordan", color: .indigo),
        .init(name: "Casey", color: .blue),
        .init(name: "Morgan", color: .cyan),
        .init(name: "Parker", color: .orange),
        .init(name: "Drew", color: .brown),
        .init(name: "Pat", color: .gray)
    ]

    private var filteredRecents: [Recipient] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return recents }
        return recents.filter { $0.name.lowercased().contains(q) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Profile header preview
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.green.gradient)
                    .frame(width: 36, height: 36)
                    .overlay(
                        Text(String(username.prefix(1)).uppercased())
                            .font(.caption).bold()
                            .foregroundColor(.white)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(username).bold().font(.subheadline)
                        if verified {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.blue)
                        }
                    }
                    Text(bio)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 10)

            // Search field
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                TextField("Search", text: $search)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
            .padding(.horizontal)
            .padding(.top, 8)

            // Suggested row
            if !suggested.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Suggested")
                        .font(.caption).bold()
                        .foregroundColor(.secondary)
                        .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(suggested) { r in
                                VStack(spacing: 6) {
                                    Button {
                                        toggle(r)
                                    } label: {
                                        ZStack(alignment: .bottomTrailing) {
                                            Circle()
                                                .fill(r.color.gradient)
                                                .frame(width: 56, height: 56)
                                                .overlay(
                                                    Text(String(r.name.prefix(1)).uppercased())
                                                        .font(.headline).bold()
                                                        .foregroundColor(.white)
                                                )
                                            if selected.contains(r.id) {
                                                Circle()
                                                    .fill(Color.accentColor)
                                                    .frame(width: 18, height: 18)
                                                    .overlay(
                                                        Image(systemName: "checkmark")
                                                            .font(.caption2).bold()
                                                            .foregroundColor(.white)
                                                    )
                                                    .offset(x: 2, y: 2)
                                            }
                                        }
                                    }
                                    .buttonStyle(.plain)

                                    HStack(spacing: 4) {
                                        Text(r.name)
                                            .font(.caption)
                                            .lineLimit(1)
                                        if r.verified {
                                            Image(systemName: "checkmark.seal.fill")
                                                .foregroundColor(.blue)
                                                .font(.caption2)
                                        }
                                    }
                                    .frame(width: 64)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 4)
                }
                .padding(.top, 8)
            }

            // Recents list + secondary actions
            List {
                Section(header: Text("Recents")) {
                    ForEach(filteredRecents) { r in
                        HStack(spacing: 12) {
                            Circle()
                                .fill(r.color.gradient)
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Text(String(r.name.prefix(1)).uppercased())
                                        .font(.subheadline).bold()
                                        .foregroundColor(.white)
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(r.name)
                                        .font(.subheadline).bold()
                                        .lineLimit(1)
                                    if r.verified {
                                        Image(systemName: "checkmark.seal.fill")
                                            .foregroundColor(.blue)
                                            .font(.caption2)
                                    }
                                }
                                Text("Active recently")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            SelectChip(isSelected: selected.contains(r.id)) {
                                toggle(r)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { toggle(r) }
                    }
                }

                Section {
                    Button(action: onCopyLink) {
                        Label("Copy Link", systemImage: "link")
                    }
                    Button(action: onShareSystem) {
                        Label("Share via…", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.white)

            // Sticky bottom send bar
            VStack(spacing: 8) {
                Button {
                    onSend()
                } label: {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text(selected.isEmpty ? "Send" : "Send (\(selected.count))")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(Color.white) // solid instead of .ultraThinMaterial
        }
        .background(Color.white.ignoresSafeArea())
    }

    private func toggle(_ r: Recipient) {
        if selected.contains(r.id) {
            selected.remove(r.id)
        } else {
            selected.insert(r.id)
        }
    }

    private struct SelectChip: View {
        let isSelected: Bool
        var action: () -> Void
        var body: some View {
            Button(action: action) {
                Text(isSelected ? "Selected" : "Select")
                    .font(.caption).bold()
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule().fill(isSelected ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
                    )
                    .overlay(
                        Capsule().stroke(isSelected ? Color.accentColor : Color(.systemGray4), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Quick Share pre-sheet

private struct QuickShareSheet: View {
    let title: String
    let subtitle: String
    var onMessages: () -> Void
    var onMail: () -> Void
    var onCopyLink: () -> Void
    var onMore: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                    .overlay(
                        Image(systemName: "person.crop.circle")
                            .foregroundColor(.white)
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(subtitle).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal)

            // Quick actions grid
            HStack(spacing: 12) {
                QuickActionButton(icon: "message.fill", label: "Messages", action: onMessages)
                QuickActionButton(icon: "envelope.fill", label: "Mail", action: onMail)
                QuickActionButton(icon: "link", label: "Copy Link", action: onCopyLink)
                QuickActionButton(icon: "ellipsis.circle.fill", label: "More…", action: onMore)
            }
            .padding(.horizontal)

            // Tip
            Text("Use More… to access AirDrop, social apps, and more.")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            Spacer(minLength: 8)
        }
        .padding(.top, 12)
        .background(Color.white.ignoresSafeArea())
    }
}

private struct QuickActionButton: View {
    let icon: String
    let label: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(.systemGray6))
                        .frame(width: 64, height: 64)
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.primary)
                }
                Text(label)
                    .font(.caption)
                    .foregroundColor(.primary)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - New Pages for Profile

private struct EditProfileView: View {
    @Binding var profile: PlayerProfile
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var username: String = ""
    @State private var bio: String = ""
    @State private var duprSingles: String = ""
    @State private var verified: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Header avatar + change photo
                VStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 86, height: 86)
                            .overlay(
                                Text(String(username.prefix(1)).uppercased())
                                    .font(.title2).bold()
                                    .foregroundColor(.white)
                            )
                    }
                    Button {
                        // Hook up image picker here
                    } label: {
                        Text("Change profile photo")
                            .font(.subheadline).bold()
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 12)

                // Editable rows (Instagram-like)
                Group {
                    EditRow(title: "Name", placeholder: "Your name", text: $name)
                    Divider()
                    EditRow(title: "Username", placeholder: "username", text: $username, keyboard: .lowercase)
                    Divider()
                    BioRow(title: "Bio", placeholder: "Write something about yourself", text: $bio)
                    Divider()
                    EditRow(title: "DUPR", placeholder: "Singles rating", text: $duprSingles, keyboard: .decimalPad)
                }
                .padding(.horizontal)

                // Links / Professional account style rows (optional)
                VStack(spacing: 0) {
                    Button {
                        // Add links flow
                    } label: {
                        HStack {
                            Text("Links")
                            Spacer()
                            Image(systemName: "chevron.right").foregroundColor(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)
                    .frame(height: 48)

                    Divider().padding(.leading)

                    Toggle(isOn: $verified) {
                        Text("Show verified badge")
                    }
                    .padding(.horizontal)
                    .frame(height: 48)
                }
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal)

                // Help text
                Text("Personal information settings are available in Account Center.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                    .padding(.top, 2)

                Spacer(minLength: 12)
            }
        }
        .background(Color.white.ignoresSafeArea())
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmedUsername.isEmpty {
                        profile.username = trimmedUsername
                    }
                    profile.bio = bio
                    profile.duprSingles = duprSingles
                    profile.verified = verified
                    dismiss()
                }
                .bold()
            }
        }
        .onAppear {
            name = profile.username.capitalized
            username = profile.username
            bio = profile.bio
            duprSingles = profile.duprSingles
            verified = profile.verified
        }
    }

    // MARK: - Subviews

    private struct EditRow: View {
        let title: String
        let placeholder: String
        @Binding var text: String
        var keyboard: Keyboard = .default

        enum Keyboard { case `default`, lowercase, decimalPad }

        var body: some View {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text(title)
                    .font(.subheadline)
                    .frame(width: 90, alignment: .leading)
                    .foregroundColor(.secondary)

                if keyboard == .decimalPad {
                    TextField(placeholder, text: $text)
                        .keyboardType(.decimalPad)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                } else if keyboard == .lowercase {
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                } else {
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(.words)
                }
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        }
    }

    private struct BioRow: View {
        let title: String
        let placeholder: String
        @Binding var text: String

        var body: some View {
            HStack(alignment: .top, spacing: 14) {
                Text(title)
                    .font(.subheadline)
                    .frame(width: 90, alignment: .leading)
                    .foregroundColor(.secondary)

                TextField(placeholder, text: $text, axis: .vertical)
                    .lineLimit(4...8) // was 3...6
                    .textInputAutocapitalization(.sentences)
                    .padding(.vertical, 2) // a touch more breathing room
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8) // was 6
        }
    }
}

private struct ProfilePostDetailView: View, Identifiable {
    let id = UUID()
    let post: ProfilePost

    var body: some View {
        VStack(spacing: 12) {
            Rectangle()
                .fill(post.color.gradient)
                .aspectRatio(1, contentMode: .fit)
                .overlay(Image(systemName: "photo").font(.system(size: 48)).foregroundColor(.white.opacity(0.8)))
                .padding()
            Text("Post Detail")
                .font(.title2).bold()
            Text("This is a placeholder detail view for a profile post.")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
        }
        .navigationTitle("Post")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct MatchDetailView: View, Identifiable {
    let id = UUID()
    let result: ProResult

    var body: some View {
        List {
            Section(header: Text("Event")) {
                Text(result.event).bold()
                HStack {
                    Label("Round", systemImage: "trophy")
                    Spacer()
                    Text(result.round)
                }
                HStack {
                    Label("Surface", systemImage: "square.grid.2x2")
                    Spacer()
                    Text(result.surface)
                }
                HStack {
                    Label("Date", systemImage: "calendar")
                    Spacer()
                    Text(result.date)
                }
            }
            Section(header: Text("Opponent")) {
                Text(result.opponent)
            }
            Section(header: Text("Score")) {
                Text(result.score).bold()
            }
            Section {
                Label(result.isWin ? "Win" : "Loss", systemImage: result.isWin ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(result.isWin ? .green : .red)
            }
        }
        .navigationTitle("Match")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct MediaItemDetailView: View, Identifiable {
    let id = UUID()
    let item: MediaItem

    var body: some View {
        VStack(spacing: 12) {
            Rectangle()
                .fill(item.color.gradient)
                .aspectRatio(1, contentMode: .fit)
                .overlay(Image(systemName: "play.rectangle.fill").font(.system(size: 48)).foregroundColor(.white.opacity(0.85)))
                .padding()
            Text("Media")
                .font(.title2).bold()
            Text("This is a placeholder media viewer.")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
        }
        .navigationTitle("Media")
        .navigationBarTitleDisplayMode(.inline)
    }
}
