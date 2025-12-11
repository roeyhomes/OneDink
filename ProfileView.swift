import SwiftUI
import PhotosUI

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

// New: Handedness + Height types
enum Handedness: String, CaseIterable, Identifiable, Codable {
    case left = "Left"
    case right = "Right"

    var id: String { rawValue }
    var emoji: String { self == .left ? "👈" : "👉" }
}

struct Height: Equatable, Codable {
    var feet: Int
    var inches: Int

    var formatted: String {
        "\(feet)'\(inches)\""
    }
}

// Extended profile model with handedness, height, and avatar
struct PlayerProfile {
    var username: String
    var verified: Bool
    var bio: String
    var duprSingles: String
    var followers: Int
    var following: Int
    var postsCount: Int

    var handedness: Handedness
    var height: Height

    // New: avatar image (optional)
    var avatarImage: UIImage? = nil

    static let sample = PlayerProfile(
        username: "alexjohnson",
        verified: true,
        bio: "Pro pickleball athlete • Soft hands at the kitchen • 2024 US Open Champ",
        duprSingles: "5.8",
        followers: 12400,
        following: 312,
        postsCount: 86,
        handedness: .right,
        height: Height(feet: 5, inches: 10),
        avatarImage: nil
    )
}

struct ProfileView: View {
    // Pull joined tournaments from the same store used by GroupsView
    @EnvironmentObject private var tournaments: TournamentsStore
    // Access the feed to add posts
    @EnvironmentObject private var feed: FeedStore

    @State private var section: ProfileSection = .posts
    @State private var showLauncher = false
    @State private var showMessages = false

    @State private var profile = PlayerProfile.sample
    @State private var posts: [ProfilePost] = ProfilePost.sample
    // Keep local sample for fallback if no joined tournaments exist
    @State private var matches: [ProResult] = ProResult.sample
    @State private var media: [MediaItem] = MediaItem.sample

    // Simple composer state
    @State private var showComposer = false
    @State private var draftCaption: String = ""
    @State private var draftColor: Color = .green

    @State private var quickComposerShowPhotoPicker = false
    @State private var quickComposerPickedItem: PhotosPickerItem? = nil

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
                        .padding(.top, 12)

                    FullWidthSegmentBar(selection: $section)
                        .padding(.top, 4)

                    switch section {
                    case .posts:
                        postsFeed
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
                    FollowersFollowingListView(mode: .followers, users: sampleFollowers)
                        .navigationTitle("Followers")
                        .navigationBarTitleDisplayMode(.inline)
                case .following:
                    FollowersFollowingListView(mode: .following, users: sampleFollowing)
                        .navigationTitle("Following")
                        .navigationBarTitleDisplayMode(.inline)
                }
            }
            .sheet(isPresented: $showShare) {
                ShareSheet(activityItems: shareItems)
            }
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
            // Simple composer sheet for adding a feed post -- replaced with new Threads-like create page
            .sheet(isPresented: $showComposer) {
                CreateThreadPostView(
                    username: profile.username,
                    onCancel: { showComposer = false },
                    onPost: { caption, imageColor in
                        // Create a feed post using caption and optional color placeholder
                        let trimmed = caption.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        let new = FeedPost(
                            username: profile.username,
                            avatarColor: .green,
                            imageColor: (imageColor ?? Color.accentColor.opacity(0.2)),
                            liked: false,
                            likes: 0,
                            caption: trimmed,
                            timeAgo: "now",
                            comments: []
                        )
                        feed.posts.insert(new, at: 0)
                        profile.postsCount += 1
                        showComposer = false
                    }
                )
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
            .photosPicker(isPresented: $quickComposerShowPhotoPicker, selection: $quickComposerPickedItem, matching: .images, preferredItemEncoding: .automatic)
            .task(id: quickComposerPickedItem) {
                guard let item = quickComposerPickedItem else { return }
                if let data = try? await item.loadTransferable(type: Data.self) {
                    let hash = abs(data.hashValue)
                    let colors: [Color] = [.green, .teal, .mint, .cyan, .blue, .purple, .pink, .orange]
                    draftColor = colors[hash % colors.count].opacity(0.4)
                    draftCaption = ""
                    showComposer = true
                }
                quickComposerPickedItem = nil
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 10) {
            // Row with avatar and stats/name
            HStack(alignment: .top, spacing: 14) {
                // Left: Avatar
                ZStack {
                    let outerSize: CGFloat = 86
                    let innerSize: CGFloat = outerSize - 8
                    PaddleAvatar(
                        size: outerSize,
                        fill: LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing),
                        ringColor: nil,
                        ringLineWidth: 0
                    ) {
                        Group {
                            if let img = profile.avatarImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Text(String(profile.username.prefix(1)).uppercased())
                                    .font(.title2).bold()
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                            }
                        }
                        .frame(width: innerSize, height: innerSize)
                        .clipped()
                        .mask(
                            PaddleShape()
                                .frame(width: innerSize, height: innerSize)
                        )
                    }
                }

                // Right: Name and stats (bio removed from here)
                VStack(alignment: .leading, spacing: 10) {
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
                        duprChip(profile.duprSingles)
                            .fixedSize()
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
                    .padding(.top, 2)
                }
            }
            .padding(.horizontal)

            // Bio moved below avatar row so it starts under the profile pic
            HStack(alignment: .top) {
                // Left spacer matching avatar width so bio aligns with right column
                Color.clear
                    .frame(width: 86) // avatar outer size
                Text(profile.bio)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                Spacer(minLength: 0)
            }
            .padding(.horizontal)

            // Line 2: chips (left), prominent centered plus, share & edit (right)
            ZStack {
                // Left-aligned chips
                HStack(spacing: 9) {
                    RoundedChip(text: "\(profile.handedness.emoji) \(profile.handedness.rawValue.lowercased())")
                    RoundedChip(text: profile.height.formatted)
                    Spacer()
                }

                // Center: plus button exactly centered in the row
                Button {
                    draftCaption = ""
                    draftColor = .green
                    showComposer = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.accentColor)
                            .frame(width: 52, height: 52)
                            .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)

                        Image(systemName: "plus")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .accessibilityLabel("Add Post")
                }
                .buttonStyle(.plain)

                // Right-aligned actions
                HStack(spacing: 9) {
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
            Text("DUPR \(value)")
                .font(.callout).bold()
                .lineLimit(1)
                .minimumScaleFactor(0.9)
        }
        .foregroundColor(.blue)
        .padding(.horizontal, 8)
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

    private var postsFeed: some View {
        // Filter global feed by this profile's username
        let userPosts = feed.posts.filter { $0.username == profile.username }
        return LazyVStack(alignment: .leading, spacing: 0) {
            // Quick composer at top (Facebook-like)
            PostQuickComposer(
                username: profile.username,
                onWrite: {
                    draftCaption = ""
                    draftColor = .green
                    showComposer = true
                },
                onAddPhoto: {
                    quickComposerShowPhotoPicker = true
                }
            )
            .padding(.horizontal)
            .padding(.top, 8)
            Divider().padding(.leading, 56)

            ForEach(userPosts) { post in
                // Local expanded state not persisted by id in profile; keep collapsed
                ProfileThreadsPostCell(
                    post: post,
                    isExpanded: false,
                    onToggleComments: { },
                    onAddComment: { _ in },
                    onOptions: { },
                    onSharePost: { }
                )
                .environmentObject(feed)
                Divider().padding(.leading, 56)
            }
            if userPosts.isEmpty {
                Text("No posts yet.")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 24)
            }
        }
    }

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

    // Matches: show same cards as GroupsView "My Tournaments"
    private var matchesList: some View {
        VStack(spacing: 12) {
            if tournaments.joined.isEmpty {
                Text("No upcoming tournaments you’ve joined.")
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
            } else {
                ForEach(tournaments.joined) { event in
                    NavigationLink {
                        EventDetailsView(event: event)
                    } label: {
                        EventCard(event: event)
                            .padding(.horizontal)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.bottom, 24)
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

    // MARK: - Add Post to Feed

    private func addPostToFeed() {
        let caption = draftCaption.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !caption.isEmpty else { return }

        let new = FeedPost(
            username: profile.username,
            avatarColor: .green,          // simple mapping; could derive from avatar
            imageColor: draftColor.opacity(0.4),
            liked: false,
            likes: 0,
            caption: caption,
            timeAgo: "now",
            comments: []
        )
        feed.posts.insert(new, at: 0)
        profile.postsCount += 1
    }
}

// MARK: - Quick Composer (Facebook-like)
private struct PostQuickComposer: View {
    let username: String
    var onWrite: () -> Void
    var onAddPhoto: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Circle()
                .fill(Color.green.gradient)
                .frame(width: 36, height: 36)
                .overlay(
                    Text(String(username.prefix(1)).uppercased())
                        .font(.caption).bold()
                        .foregroundColor(.white)
                )

            Button(action: onWrite) {
                Text("Write something…")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
            }
            .buttonStyle(.plain)

            Button(action: onAddPhoto) {
                Image(systemName: "photo.fill.on.rectangle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.blue)
                    .frame(width: 36, height: 36)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemGroupedBackground)))
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Threads-like post cell for Profile
private struct ProfileThreadsPostCell: View {
    @EnvironmentObject private var feed: FeedStore

    let post: FeedPost
    let isExpanded: Bool
    var onToggleComments: () -> Void
    var onAddComment: (String) -> Void
    var onOptions: () -> Void
    var onSharePost: () -> Void

    @State private var draftComment: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack(alignment: .top, spacing: 10) {
                Circle()
                    .fill(post.avatarColor.gradient)
                    .frame(width: 36, height: 36)
                    .overlay(
                        Text(String(post.username.prefix(1)).uppercased())
                            .font(.caption).bold()
                            .foregroundColor(.white)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(post.username).font(.subheadline).bold()
                        Spacer()
                        Button(action: onOptions) {
                            Image(systemName: "ellipsis")
                                .rotationEffect(.degrees(90))
                                .foregroundColor(.primary)
                        }
                        .buttonStyle(.plain)
                    }

                    // Caption
                    Text(post.caption)
                        .font(.subheadline)
                }
            }

            // Media
            Rectangle()
                .fill(post.imageColor.gradient)
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    Image(systemName: "photo")
                        .font(.system(size: 44, weight: .light))
                        .foregroundColor(.white.opacity(0.75))
                )

            // Actions
            HStack(spacing: 16) {
                Button { /* local like demo */ } label: {
                    Image(systemName: post.liked ? "heart.fill" : "heart")
                        .foregroundColor(post.liked ? .red : .primary)
                        .font(.system(size: 20, weight: .semibold))
                }
                .buttonStyle(.plain)

                Button(action: onToggleComments) {
                    Image(systemName: "bubble.right")
                        .font(.system(size: 20, weight: .semibold))
                }
                .buttonStyle(.plain)

                Button(action: onSharePost) {
                    Image(systemName: "paperplane")
                        .font(.system(size: 20, weight: .semibold))
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    feed.toggleSave(for: post.id)
                } label: {
                    Image(systemName: post.isSaved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 20, weight: .semibold))
                }
                .buttonStyle(.plain)
            }

            // Likes + time
            Text("\(post.likes) likes")
                .font(.subheadline).bold()
            Text(post.timeAgo.uppercased())
                .font(.caption2)
                .foregroundColor(.secondary)

            // Inline comments
            if isExpanded {
                VStack(spacing: 8) {
                    ForEach(post.comments) { c in
                        CommentRow(comment: c)
                    }
                    CommentInputRow(
                        text: $draftComment,
                        onSend: {
                            let text = draftComment
                            onAddComment(text)
                            draftComment = ""
                        }
                    )
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
}

// MARK: - Rows

private struct MatchRow: View {
    let result: ProResult

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill((result.isWin ? Color.green : Color.blue).opacity(0.18)) // neutral blue when unknown
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "trophy")
                        .font(.headline).bold()
                        .foregroundColor(result.isWin ? .green : .blue)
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
                // Use opponent as secondary (here it's Event.title)
                Text("\(result.opponent) • \(result.round) • \(result.surface)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                if !result.score.isEmpty {
                    Text(result.score)
                        .font(.footnote).bold()
                }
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
            .background(Color.white)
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

            HStack(spacing: 12) {
                QuickActionButton(icon: "message.fill", label: "Messages", action: onMessages)
                QuickActionButton(icon: "envelope.fill", label: "Mail", action: onMail)
                QuickActionButton(icon: "link", label: "Copy Link", action: onCopyLink)
                QuickActionButton(icon: "ellipsis.circle.fill", label: "More…", action: onMore)
            }
            .padding(.horizontal)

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

// MARK: - Threads-like Create Post Page
private struct CreateThreadPostView: View {
    let username: String
    var onCancel: () -> Void
    var onPost: (_ caption: String, _ imageColor: Color?) -> Void

    @State private var caption: String = ""
    @State private var showPhotoPicker = false
    @State private var pickedPhotoItem: PhotosPickerItem? = nil
    @State private var placeholderColor: Color? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Header: avatar + username
                    HStack(spacing: 12) {
                        Circle()
                            .fill(Color.green.gradient)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Text(String(username.prefix(1)).uppercased())
                                    .font(.caption).bold()
                                    .foregroundColor(.white)
                            )
                        Text(username).font(.subheadline).bold()
                        Spacer()
                    }
                    .padding(.top, 8)

                    // Caption input (Threads-like)
                    TextEditor(text: $caption)
                        .font(.body)
                        .frame(minHeight: 120)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                        .overlay(
                            Group {
                                if caption.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Text("Start a thread…")
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 14)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        )

                    // Media preview (placeholder color block if selected)
                    if let color = placeholderColor {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(color.gradient)
                            .frame(height: 220)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 44, weight: .light))
                                    .foregroundColor(.white.opacity(0.75))
                            )
                    }

                    // Action row: add photo (more actions can be added similarly)
                    HStack(spacing: 12) {
                        Button {
                            showPhotoPicker = true
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "photo.fill.on.rectangle.fill")
                                    .foregroundColor(.blue)
                                Text("Add photo")
                                    .font(.subheadline).bold()
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemGroupedBackground)))
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 16)
            }
            .navigationTitle("New Thread")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        onPost(caption, placeholderColor)
                    }
                    .disabled(caption.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        // Photo picker and loader
        .photosPicker(isPresented: $showPhotoPicker, selection: $pickedPhotoItem, matching: .images, preferredItemEncoding: .automatic)
        .task(id: pickedPhotoItem) {
            guard let item = pickedPhotoItem else { return }
            if let data = try? await item.loadTransferable(type: Data.self) {
                // Map image to a stable color placeholder for this demo
                let hash = abs(data.hashValue)
                let colors: [Color] = [.green, .teal, .mint, .cyan, .blue, .purple, .pink, .orange]
                placeholderColor = colors[hash % colors.count].opacity(0.4)
            }
            pickedPhotoItem = nil
        }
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

    // New: handedness and height editors
    @State private var handedness: Handedness = .right
    @State private var heightFeet: Int = 5
    @State private var heightInches: Int = 10

    private let feetRange = Array(3...7)
    private let inchesRange = Array(0...11)

    // New: photo picker
    @State private var showingPicker = false
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var tempAvatarImage: UIImage? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Header avatar + change photo
                VStack(spacing: 10) {
                    let outerSize: CGFloat = 86
                    let innerSize: CGFloat = outerSize - 8
                    PaddleAvatar(
                        size: outerSize,
                        fill: LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing),
                        ringColor: nil,
                        ringLineWidth: 0
                    ) {
                        Group {
                            if let img = tempAvatarImage ?? profile.avatarImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Text(String(username.prefix(1)).uppercased())
                                    .font(.title2).bold()
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                            }
                        }
                        .frame(width: innerSize, height: innerSize)
                        .clipped()
                        .mask(
                            PaddleShape()
                                .frame(width: innerSize, height: innerSize)
                        )
                    }
                    Button {
                        showingPicker = true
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

                // Handedness + Height
                VStack(spacing: 0) {
                    HStack(alignment: .center) {
                        Text("Handed")
                            .font(.subheadline)
                            .frame(width: 90, alignment: .leading)
                            .foregroundColor(.secondary)
                        Picker("", selection: $handedness) {
                            ForEach(Handedness.allCases) { h in
                                Text(h.rawValue).tag(h)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .frame(height: 48)
                    .padding(.horizontal)

                    Divider().padding(.leading)

                    HStack(alignment: .center, spacing: 14) {
                        Text("Height")
                            .font(.subheadline)
                            .frame(width: 90, alignment: .leading)
                            .foregroundColor(.secondary)

                        HStack(spacing: 10) {
                            Picker("Feet", selection: $heightFeet) {
                                ForEach(feetRange, id: \.self) { f in
                                    Text("\(f) ft").tag(f)
                                }
                            }
                            .pickerStyle(.menu)

                            Picker("Inches", selection: $heightInches) {
                                ForEach(inchesRange, id: \.self) { i in
                                    Text("\(i) in").tag(i)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                        Spacer()
                    }
                    .frame(height: 48)
                    .padding(.horizontal)
                }
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal)

                // Links / Professional account style rows (optional)
                VStack(spacing: 0) {
                    Button { } label: {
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
                    profile.handedness = handedness
                    profile.height = Height(feet: heightFeet, inches: heightInches)
                    if let img = tempAvatarImage {
                        profile.avatarImage = img
                    }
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
            handedness = profile.handedness
            heightFeet = profile.height.feet
            heightInches = profile.height.inches
            tempAvatarImage = profile.avatarImage
        }
        .photosPicker(isPresented: $showingPicker, selection: $selectedItem, matching: .images, preferredItemEncoding: .automatic)
        .task(id: selectedItem) {
            guard let item = selectedItem else { return }
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                tempAvatarImage = image
            }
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
                    .lineLimit(4...8)
                    .textInputAutocapitalization(.sentences)
                    .padding(.vertical, 2)
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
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
            if !result.opponent.isEmpty {
                Section(header: Text("Details")) {
                    Text(result.opponent)
                }
            }
            if !result.score.isEmpty {
                Section(header: Text("Score")) {
                    Text(result.score).bold()
                }
            }
            if !result.score.isEmpty {
                Section {
                    Label(result.isWin ? "Win" : "Loss", systemImage: result.isWin ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(result.isWin ? .green : .red)
                }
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
// MARK: - Fallback Comment UI

// A minimal comment row that tries to read common fields (username, text, timeAgo)
// from the provided comment model using reflection, and otherwise falls back to a
// string description. This keeps ProfileView self-contained if shared components
// are not available in this target.
private struct CommentRow: View {
    let comment: Any

    // Best-effort extracted fields
    private var username: String? {
        reflectString(key: "username")
    }
    private var text: String? {
        reflectString(key: "text") ?? reflectString(key: "body") ?? reflectString(key: "content")
    }
    private var timeAgo: String? {
        reflectString(key: "timeAgo")
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(Color.gray.opacity(0.25))
                .frame(width: 28, height: 28)
                .overlay(
                    Text(String((username ?? "?").prefix(1)).uppercased())
                        .font(.caption2).bold()
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    if let username = username, !username.isEmpty {
                        Text(username).font(.caption).bold()
                    }
                    if let time = timeAgo, !time.isEmpty {
                        Text(time.uppercased())
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                if let text = text, !text.isEmpty {
                    Text(text)
                        .font(.caption)
                        .foregroundColor(.primary)
                } else {
                    // Fallback render
                    Text(String(describing: comment))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.secondarySystemBackground).opacity(0.0))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    // Reflection helper to read a String property by key name
    private func reflectString(key: String) -> String? {
        let mirror = Mirror(reflecting: comment)
        for child in mirror.children {
            if child.label == key {
                if let value = child.value as? String { return value }
            }
        }
        // Also check one level deeper in case the comment is a wrapper struct
        for child in mirror.children {
            let childMirror = Mirror(reflecting: child.value)
            for nested in childMirror.children {
                if nested.label == key, let value = nested.value as? String { return value }
            }
        }
        return nil
    }
}

// Simple input row with a text field and a Send button
private struct CommentInputRow: View {
    @Binding var text: String
    var onSend: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            TextField("Add a comment…", text: $text, axis: .vertical)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled(false)
                .font(.subheadline)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemGray6)))

            Button(action: {
                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return }
                onSend()
            }) {
                Text("Send")
                    .font(.subheadline).bold()
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 10).fill(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color(.systemGray5) : Color.accentColor.opacity(0.15)))
            }
            .buttonStyle(.plain)
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal, 8)
    }
}

