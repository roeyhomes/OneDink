import SwiftUI

struct MessagesView: View {
    // MARK: - Models
    struct Conversation: Identifiable, Hashable {
        let id = UUID()
        let title: String
        let lastMessage: String
        let timeAgo: String
        let color: Color
        var unreadCount: Int
        var isOnline: Bool
        var pinned: Bool
        var muted: Bool
    }

    enum InboxSegment: String, CaseIterable {
        case primary = "Primary"
        case general = "General"
        case requests = "Requests"
    }

    // MARK: - State
    @State private var segment: InboxSegment = .primary
    @State private var search = ""
    @State private var isRefreshing = false

    @State private var conversations: [Conversation] = [
        .init(title: "Alex",   lastMessage: "See you at the courts!", timeAgo: "2m",  color: .blue,  unreadCount: 2, isOnline: true,  pinned: true,  muted: false),
        .init(title: "Jamie",  lastMessage: "What time works?",       timeAgo: "15m", color: .pink,  unreadCount: 0, isOnline: false, pinned: false, muted: false),
        .init(title: "Taylor", lastMessage: "Let's play doubles.",    timeAgo: "1h",  color: .green, unreadCount: 1, isOnline: true,  pinned: false, muted: true),
        .init(title: "Riley",  lastMessage: "Got a new paddle 🔥",    timeAgo: "3h",  color: .orange,unreadCount: 0, isOnline: false, pinned: false, muted: false),
        .init(title: "Sam",    lastMessage: "Saturday round robin?",  timeAgo: "1d",  color: .purple,unreadCount: 0, isOnline: false, pinned: false, muted: false)
    ]

    // Brand dark green, matching other views
    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                // Segmented control (Primary / General / Requests)
                Picker("Inbox", selection: $segment) {
                    ForEach(InboxSegment.allCases, id: \.self) { seg in
                        Text(seg.rawValue).tag(seg)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Search pill
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search", text: $search)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                .padding(.horizontal)

                // Active row (stories-like)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(activeProfiles) { p in
                            VStack(spacing: 6) {
                                ZStack(alignment: .bottomTrailing) {
                                    Circle()
                                        .fill(p.color.gradient)
                                        .frame(width: 64, height: 64)
                                        .overlay(
                                            Text(String(p.name.prefix(1)).uppercased())
                                                .font(.headline).bold()
                                                .foregroundColor(.white)
                                        )

                                    // Online indicator
                                    Circle()
                                        .fill(Color.green)
                                        .frame(width: 14, height: 14)
                                        .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2))
                                        .offset(x: 3, y: 3)
                                }
                                Text(p.name)
                                    .font(.caption)
                                    .foregroundColor(.primary)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 2)
                    .padding(.bottom, 4)
                }

                // Conversations list
                List {
                    ForEach(filteredConversations) { convo in
                        NavigationLink(value: convo) {
                            ConversationRow(convo: convo)
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                togglePinned(convo)
                            } label: {
                                Label(convo.pinned ? "Unpin" : "Pin", systemImage: "pin")
                            }
                            .tint(.yellow)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                delete(convo)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button {
                                toggleMuted(convo)
                            } label: {
                                Label(convo.muted ? "Unmute" : "Mute", systemImage: "bell.slash")
                            }
                            .tint(.gray)
                        }
                    }
                }
                .listStyle(.plain)
                .refreshable {
                    await refresh()
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("pickle")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("Pickle")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            // camera action (optional)
                        } label: {
                            Image(systemName: "camera")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        Button {
                            // compose/new message
                        } label: {
                            Image(systemName: "square.and.pencil")
                                .font(.system(size: 18, weight: .semibold))
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle("Messages")
            .navigationDestination(for: Conversation.self) { convo in
                ChatDetailView(conversationTitle: convo.title)
            }
        }
    }

    // MARK: - Data helpers

    private var filteredConversations: [Conversation] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let base = conversations
            .sorted { lhs, rhs in
                if lhs.pinned != rhs.pinned { return lhs.pinned && !rhs.pinned }
                return lhs.timeAgoOrder < rhs.timeAgoOrder
            }

        guard !q.isEmpty else { return base }
        return base.filter { $0.title.lowercased().contains(q) || $0.lastMessage.lowercased().contains(q) }
    }

    private var activeProfiles: [ActiveProfile] {
        // synthesize "active now" from conversations
        conversations
            .filter { $0.isOnline }
            .map { ActiveProfile(name: $0.title, color: $0.color) }
    }

    private func togglePinned(_ convo: Conversation) {
        if let idx = conversations.firstIndex(of: convo) {
            conversations[idx].pinned.toggle()
        }
    }

    private func toggleMuted(_ convo: Conversation) {
        if let idx = conversations.firstIndex(of: convo) {
            conversations[idx].muted.toggle()
        }
    }

    private func delete(_ convo: Conversation) {
        conversations.removeAll { $0.id == convo.id }
    }

    private func refresh() async {
        isRefreshing = true
        // Simulate refresh delay
        try? await Task.sleep(nanoseconds: 600_000_000)
        isRefreshing = false
    }
}

// MARK: - Row + Active model

private struct ConversationRow: View {
    let convo: MessagesView.Conversation

    var body: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(convo.color.gradient)
                    .frame(width: 54, height: 54)
                    .overlay(
                        Text(String(convo.title.prefix(1)).uppercased())
                            .font(.headline).bold()
                            .foregroundColor(.white)
                    )

                if convo.isOnline {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2))
                        .offset(x: 2, y: 2)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline) {
                    Text(convo.title)
                        .font(.subheadline).bold()
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    Spacer(minLength: 8)

                    Text(convo.timeAgo)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(convo.lastMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)

                    Spacer(minLength: 8)

                    if convo.unreadCount > 0 {
                        Text("\(convo.unreadCount)")
                            .font(.caption2).bold()
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.blue))
                    }

                    if convo.muted {
                        Image(systemName: "bell.slash.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

private struct ActiveProfile: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
}

// MARK: - Time ordering helper
private extension MessagesView.Conversation {
    // A crude ordering key to keep "2m" before "15m" before "1h" etc.
    var timeAgoOrder: Int {
        // This is purely for demo sorting. In real code, store Date and sort by that.
        // Parse "2m", "15m", "1h", "3h", "1d", etc.
        let s = timeAgo
        if s.hasSuffix("m"), let v = Int(s.dropLast()) { return v }
        if s.hasSuffix("h"), let v = Int(s.dropLast()) { return v * 60 }
        if s.hasSuffix("d"), let v = Int(s.dropLast()) { return v * 24 * 60 }
        return Int.max
    }
}
