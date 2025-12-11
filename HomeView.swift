import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var feed: FeedStore

    @State private var showMessages = false
    @State private var showLauncher = false

    // Track which posts have their comments expanded inline
    @State private var expandedPosts: Set<UUID> = []

    // Events people you follow are playing in
    @State private var followEvents: [FollowEvent] = FollowEvent.sample

    // Stories row
    @State private var stories: [StoryProfile] = StoryProfile.sample
    @State private var showingStoryAlert: StoryProfile?

    // Persisted preference: hide events section (true = collapsed/hidden)
    @AppStorage("feed.hideEvents") private var hideEvents = false

    // Navigation to event details
    @State private var selectedFollowEvent: FollowEvent?
    @State private var showEventDetails = false

    // Post options: drive the sheet directly from this item
    @State private var optionsPost: FeedPost? = nil

    // Share sheet state (used from sheets’ Share row)
    @State private var shareItems: [Any] = []
    @State private var showShareSheet = false

    // New: send sheet state for the paper plane button
    @State private var sendSheetPost: FeedPost? = nil

    // Centralized dark green for toolbar title
    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Stories
                    if !stories.isEmpty {
                        StoriesRow(stories: stories) { tapped in
                            showingStoryAlert = tapped
                        }
                        .padding(.top, 12)
                        .padding(.bottom, 8)
                    }

                    // Follow Events row
                    if !followEvents.isEmpty {
                        FollowEventsRow(events: followEvents) { ev in
                            selectedFollowEvent = ev
                            showEventDetails = true
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                    }

                    // Posts feed (Threads-like)
                    LazyVStack(alignment: .leading, spacing: 0) {
                        // Demo text-only post
                        TextOnlyDemoPostCell(
                            username: "morgan",
                            avatarColor: .purple,
                            caption: "Finally nailed my third-shot drop today 🙌 Any tips to keep it consistent?",
                            likes: 42,
                            timeAgo: "2 HRS AGO",
                            onOptions: { /* demo */ },
                            onComment: { /* demo */ },
                            onShare: { /* demo */ },
                            onSave: { /* demo */ },
                            isSaved: false
                        )
                        Divider().padding(.leading, 56)

                        ForEach(feed.posts) { post in
                            let isExpanded = expandedPosts.contains(post.id)
                            ThreadsPostCell(
                                post: post,
                                isExpanded: isExpanded,
                                onToggleComments: {
                                    if isExpanded { expandedPosts.remove(post.id) } else { expandedPosts.insert(post.id) }
                                },
                                onAddComment: { text in
                                    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                                    guard !trimmed.isEmpty else { return }
                                    feed.addComment(trimmed, to: post.id)
                                    expandedPosts.insert(post.id)
                                },
                                onOptions: { optionsPost = post },
                                onSharePost: { sendSheetPost = post }
                            )
                            .environmentObject(feed)
                            Divider().padding(.leading, 56)
                        }
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 16)
                }
            }
            // Post options (three dots) sheet
            .sheet(item: $optionsPost) { selected in
                if let idx = feed.posts.firstIndex(where: { $0.id == selected.id }) {
                    PostOptionsSheet(
                        post: Binding(get: { feed.posts[idx] }, set: { feed.posts[idx] = $0 }),
                        onShare: {
                            let url = URL(string: "https://example.com/post/\(selected.id.uuidString)")!
                            let text = "\(selected.username): \(selected.caption)"
                            shareItems = [text, url]
                            showShareSheet = true
                        },
                        onCopyLink: {
                            #if os(iOS)
                            UIPasteboard.general.string = "https://example.com/post/\(selected.id.uuidString)"
                            #endif
                        },
                        onReport: {},
                        onDelete: {
                            feed.deletePost(selected.id)
                            optionsPost = nil
                        }
                    )
                    .presentationDetents([.medium]) // lock to half height
                    .presentationDragIndicator(.visible)
                } else {
                    MissingPostFallback { optionsPost = nil }
                        .presentationDetents([.medium])
                        .presentationDragIndicator(.visible)
                }
            }
            // Send half-sheet for paper plane button (Instagram-like)
            .sheet(item: $sendSheetPost) { selected in
                if let idx = feed.posts.firstIndex(where: { $0.id == selected.id }) {
                    SendOptionsSheet(
                        post: Binding(get: { feed.posts[idx] }, set: { feed.posts[idx] = $0 }),
                        onShareSystem: {
                            let url = URL(string: "https://example.com/post/\(selected.id.uuidString)")!
                            let text = "\(selected.username): \(selected.caption)"
                            shareItems = [text, url]
                            showShareSheet = true
                        },
                        onCopyLink: {
                            #if os(iOS)
                            UIPasteboard.general.string = "https://example.com/post/\(selected.id.uuidString)"
                            #endif
                        },
                        onSendTo: {
                            sendSheetPost = nil
                        }
                    )
                    .presentationDetents([.medium]) // half height only
                    .presentationDragIndicator(.visible)
                } else {
                    MissingPostFallback { sendSheetPost = nil }
                        .presentationDetents([.medium])
                        .presentationDragIndicator(.visible)
                }
            }
            // System share sheet when a "Share" row is tapped
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(activityItems: shareItems)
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
                            .foregroundColor(.primary)
                            .accessibilityLabel("Explore Pages")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showMessages = true
                    } label: {
                        Image(systemName: "paperplane")
                            .foregroundColor(.primary)
                    }
                    .accessibilityLabel("Messages")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color.white, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .navigationDestination(isPresented: $showMessages) {
                MessagesView()
            }
            .fullScreenCover(isPresented: $showLauncher) {
                AllPagesLauncher(isPresented: $showLauncher)
            }
            .alert(item: $showingStoryAlert) { story in
                Alert(
                    title: Text("\(story.name.capitalized)'s Story"),
                    message: Text("This is a placeholder. Hook up a full-screen story viewer here."),
                    dismissButton: .default(Text("OK"))
                )
            }
            .navigationDestination(isPresented: $showEventDetails) {
                if let ev = selectedFollowEvent {
                    FollowEventDetailView(event: ev)
                } else {
                    Text("Event not found")
                }
            }
        }
    }
}

// MARK: - Threads-like Post Cell
private struct ThreadsPostCell: View {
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

            // Media (optional style like Threads)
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
                Button {
                    // Local like demo: not persisted, mirrors PostActions look
                } label: {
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

            // Inline comments (collapsed by default)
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
        .background(Color.clear)
    }
}

// MARK: - Text-only demo post (no photo)
private struct TextOnlyDemoPostCell: View {
    let username: String
    let avatarColor: Color
    let caption: String
    let likes: Int
    let timeAgo: String
    var onOptions: () -> Void
    var onComment: () -> Void
    var onShare: () -> Void
    var onSave: () -> Void
    var isSaved: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack(alignment: .top, spacing: 10) {
                Circle()
                    .fill(avatarColor.gradient)
                    .frame(width: 36, height: 36)
                    .overlay(
                        Text(String(username.prefix(1)).uppercased())
                            .font(.caption).bold()
                            .foregroundColor(.white)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(username).font(.subheadline).bold()
                        Spacer()
                        Button(action: onOptions) {
                            Image(systemName: "ellipsis")
                                .rotationEffect(.degrees(90))
                                .foregroundColor(.primary)
                        }
                        .buttonStyle(.plain)
                    }

                    // Caption only (no media)
                    Text(caption)
                        .font(.subheadline)
                }
            }

            // Actions (no media above)
            HStack(spacing: 16) {
                Button(action: onComment) {
                    Image(systemName: "bubble.right")
                        .font(.system(size: 20, weight: .semibold))
                }
                .buttonStyle(.plain)

                Button(action: onShare) {
                    Image(systemName: "paperplane")
                        .font(.system(size: 20, weight: .semibold))
                }
                .buttonStyle(.plain)

                Spacer()

                Button(action: onSave) {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 20, weight: .semibold))
                }
                .buttonStyle(.plain)
            }

            // Likes + time
            Text("\(likes) likes")
                .font(.subheadline).bold()
            Text(timeAgo.uppercased())
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
}

// MARK: - Models (file-scoped to avoid redeclaration conflicts)
// Removed FeedPost/FeedComment from here; now in FeedStore.swift

// New simple match models for the event detail view
struct Team: Identifiable {
    let id = UUID()
    let name: String
    let players: [String]
}

struct Match: Identifiable {
    let id = UUID()
    let teamA: Team
    let teamB: Team
    let round: String
    let time: String
    let court: String?
}

// Follows’ events model
struct FollowEvent: Identifiable {
    let id = UUID()
    let personName: String
    let personColor: Color
    let eventTitle: String
    let when: String
    let location: String
    let dupr: Double
    let isFree: Bool

    // New: tournament grouping + a featured match for this event
    let tournamentTitle: String
    let match: Match

    static let sample: [FollowEvent] = [
        .init(
            personName: "alex",
            personColor: .blue,
            eventTitle: "Round Robin @ Civic Center",
            when: "Today • 6:00 PM",
            location: "1.2 mi",
            dupr: 3.5,
            isFree: true,
            tournamentTitle: "Civic Center Open",
            match: Match(
                teamA: Team(name: "Team A", players: ["Alex", "Riley"]),
                teamB: Team(name: "Team B", players: ["Taylor", "Sam"]),
                round: "Round Robin",
                time: "6:00 PM",
                court: "Court 2"
            )
        ),
        .init(
            personName: "jamie",
            personColor: .pink,
            eventTitle: "Doubles Ladder",
            when: "Sat 10:00 AM",
            location: "5.7 mi",
            dupr: 4.2,
            isFree: true,
            tournamentTitle: "Civic Center Open",
            match: Match(
                teamA: Team(name: "Power Dinks", players: ["Jamie", "Quinn"]),
                teamB: Team(name: "Kitchen Kings", players: ["Morgan", "Casey"]),
                round: "Quarterfinal",
                time: "10:00 AM",
                court: "Court 1"
            )
        ),
        .init(
            personName: "riley",
            personColor: .orange,
            eventTitle: "Beginner Clinic",
            when: "Tomorrow 9:00 AM",
            location: "3.4 mi",
            dupr: 2.5,
            isFree: false,
            tournamentTitle: "Maple Park Classic",
            match: Match(
                teamA: Team(name: "The Starters", players: ["Riley", "Avery"]),
                teamB: Team(name: "First Timers", players: ["Jordan", "Casey"]),
                round: "Clinic Match",
                time: "9:30 AM",
                court: "Court 3"
            )
        )
    ]
}

// Story model
struct StoryProfile: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let color: Color
    var hasNew: Bool

    static let sample: [StoryProfile] = [
        .init(name: "you", color: .gray, hasNew: false),
        .init(name: "alex", color: .blue, hasNew: true),
        .init(name: "jamie", color: .pink, hasNew: true),
        .init(name: "taylor", color: .green, hasNew: false),
        .init(name: "riley", color: .orange, hasNew: true),
        .init(name: "sam", color: .purple, hasNew: false),
        .init(name: "avery", color: .mint, hasNew: true),
        .init(name: "quinn", color: .teal, hasNew: false)
    ]
}

// MARK: - Cells

private struct PostCell: View {
    @EnvironmentObject private var feed: FeedStore

    @Binding var post: FeedPost
    let isExpanded: Bool
    var onToggleComments: () -> Void
    var onAddComment: (String) -> Void
    var onOptions: () -> Void
    var onSharePost: () -> Void

    @State private var draftComment: String = ""

    var body: some View {
        VStack(spacing: 8) {
            PostHeader(username: post.username, avatarColor: post.avatarColor, onOptions: onOptions)

            Rectangle()
                .fill(post.imageColor.gradient)
                .frame(maxWidth: .infinity)
                .frame(height: 360)
                .overlay(
                    Image(systemName: "photo")
                        .font(.system(size: 48, weight: .light))
                        .foregroundColor(.white.opacity(0.7))
                )

            PostActions(
                liked: .constant(post.liked), // like toggling is local in this demo
                likes: .constant(post.likes),
                onComment: onToggleComments,
                onShare: onSharePost,
                onSave: {
                    feed.toggleSave(for: post.id)
                },
                isSaved: post.isSaved
            )

            Text("\(post.likes) likes")
                .font(.subheadline).bold()
                .padding(.horizontal)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(post.username).bold()
                Text(post.caption)
            }
            .font(.subheadline)
            .lineLimit(2)
            .padding(.horizontal)

            Button(action: onToggleComments) {
                HStack {
                    Text(isExpanded ? "Hide comments" : "View all \(post.comments.count) comments")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .animation(.easeInOut(duration: 0.18), value: isExpanded)
                }
                .padding(.horizontal)
                .padding(.top, 2)
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 8) {
                    ForEach(post.comments) { c in
                        CommentRow(comment: c)
                            .padding(.horizontal)
                    }

                    CommentInputRow(
                        text: $draftComment,
                        onSend: {
                            let text = draftComment
                            onAddComment(text)
                            draftComment = ""
                        }
                    )
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            Text(post.timeAgo.uppercased())
                .font(.caption2)
                .foregroundColor(.secondary)
                .padding(.horizontal)
                .padding(.top, 2)
        }
    }
}

private struct PostHeader: View {
    let username: String
    let avatarColor: Color
    var onOptions: () -> Void

    var body: some View {
        HStack {
            Circle()
                .fill(avatarColor.gradient)
                .frame(width: 36, height: 36)
                .overlay(
                    Text(String(username.prefix(1)).uppercased())
                        .font(.caption).bold()
                        .foregroundColor(.white)
                )

            Text(username)
                .font(.subheadline).bold()

            Spacer()

            Button {
                onOptions()
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .foregroundColor(.primary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

private struct PostActions: View {
    @Binding var liked: Bool
    @Binding var likes: Int
    var onComment: () -> Void
    var onShare: () -> Void
    var onSave: () -> Void
    var isSaved: Bool

    var body: some View {
        HStack(spacing: 16) {
            Button {
                liked.toggle()
                likes += liked ? 1 : -1
            } label: {
                Image(systemName: liked ? "heart.fill" : "heart")
                    .foregroundColor(liked ? .red : .primary)
                    .font(.system(size: 22, weight: .semibold))
            }
            .buttonStyle(.plain)

            Button {
                onComment()
            } label: {
                Image(systemName: "bubble.right")
                    .font(.system(size: 22, weight: .semibold))
            }
            .buttonStyle(.plain)

            Button {
                onShare()
            } label: {
                Image(systemName: "paperplane")
                    .font(.system(size: 22, weight: .semibold))
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                onSave()
            } label: {
                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 22, weight: .semibold))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
        .padding(.top, 4)
    }
}

// MARK: - Comments UI (inline components)

private struct CommentRow: View {
    let comment: FeedComment

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(Color.accentColor.gradient)
                .frame(width: 24, height: 24)
                .overlay(
                    Text(String(comment.username.prefix(1)).uppercased())
                        .font(.caption2).bold()
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(comment.username).bold()
                    Text(comment.timeAgo.uppercased())
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Text(comment.text)
                    .font(.subheadline)
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }
}

private struct CommentInputRow: View {
    @Binding var text: String
    var onSend: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            TextField("Add a comment…", text: $text, axis: .vertical)
                .textInputAutocapitalization(.sentences)
                .lineLimit(1...4)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))

            Button(action: onSend) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 18, weight: .semibold))
            }
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }
}

// MARK: - Follow Events UI
// ... other views unchanged (StoriesRow, FollowEventsRow, FollowEventDetailView, sheets, ShareSheet)

