import SwiftUI
import UIKit

// MARK: - Paddle Shape + Avatar

// A simple pickleball paddle: rounded-rect head with a short handle.
struct PaddleShape: InsettableShape {
    // Handle proportion relative to total height
    var handleHeightRatio: CGFloat = 0.28
    var handleWidthRatio: CGFloat = 0.36
    var cornerRadiusRatio: CGFloat = 0.28

    // Required for InsettableShape
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Inset the rect to ensure strokeBorder draws inside the shape boundary
        let rect = rect.insetBy(dx: insetAmount, dy: insetAmount)

        let w = rect.width
        let h = rect.height

        let handleH = h * handleHeightRatio
        let headH = h - handleH
        let handleW = w * handleWidthRatio
        let corner = min(w, headH) * cornerRadiusRatio

        // Head is a rounded rect occupying the top portion
        let headRect = CGRect(x: rect.minX, y: rect.minY, width: w, height: headH)
        let headPath = RoundedRectangle(cornerRadius: corner, style: .continuous).path(in: headRect)

        // Handle is a rounded rect centered horizontally at the bottom
        let handleX = rect.minX + (w - handleW) / 2
        let handleRect = CGRect(
            x: handleX,
            y: rect.minY + headH - (corner * 0.35),
            width: handleW,
            height: handleH + (corner * 0.35)
        )
        let handlePath = RoundedRectangle(cornerRadius: handleW * 0.25, style: .continuous).path(in: handleRect)

        path.addPath(headPath)
        path.addPath(handlePath)

        return path
    }

    // Required for InsettableShape
    func inset(by amount: CGFloat) -> PaddleShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }
}

// A reusable avatar in the paddle silhouette with optional ring.
struct PaddleAvatar<Fill: ShapeStyle, Overlay: View>: View {
    let size: CGFloat
    let fill: Fill
    let ringColor: Color?
    let ringLineWidth: CGFloat
    @ViewBuilder var overlay: () -> Overlay

    init(size: CGFloat,
         fill: Fill,
         ringColor: Color? = nil,
         ringLineWidth: CGFloat = 3,
         @ViewBuilder overlay: @escaping () -> Overlay) {
        self.size = size
        self.fill = fill
        self.ringColor = ringColor
        self.ringLineWidth = ringLineWidth
        self.overlay = overlay
    }

    var body: some View {
        ZStack {
            if let ringColor {
                PaddleShape()
                    .strokeBorder(ringColor, lineWidth: ringLineWidth)
                    .frame(width: size, height: size)
            }
            PaddleShape()
                .fill(fill)
                .frame(width: size - 8, height: size - 8)
                .overlay(overlay())
        }
    }
}

// MARK: - StoriesRow
struct StoriesRow: View {
    struct StoryProfileLite: Identifiable, Equatable {
        let id: UUID
        let name: String
        let color: Color
        var hasNew: Bool
    }

    let stories: [StoryProfileLite]
    var onTap: (StoryProfileLite) -> Void

    // Strongly-typed initializer for HomeView's StoryProfile
    init(stories: [StoryProfile], onTap: @escaping (StoryProfile) -> Void) {
        let lites = stories.map { StoryProfileLite(id: $0.id, name: $0.name, color: $0.color, hasNew: $0.hasNew) }
        self.stories = lites
        self.onTap = { lite in
            if let original = stories.first(where: { $0.id == lite.id }) {
                onTap(original)
            }
        }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(stories) { story in
                    Button {
                        onTap(story)
                    } label: {
                        VStack(spacing: 6) {
                            // Paddle-shaped story avatar with ring
                            PaddleAvatar(
                                size: 70,
                                fill: story.color.gradient,
                                ringColor: story.hasNew ? .red : Color.gray.opacity(0.3),
                                ringLineWidth: 3
                            ) {
                                Text(String(story.name.prefix(1)).uppercased())
                                    .font(.headline).bold()
                                    .foregroundColor(.white)
                            }

                            Text(story.name)
                                .font(.caption)
                                .foregroundColor(.primary)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - FollowEventsRow
struct FollowEventsRow: View {
    struct FollowEventLite: Identifiable {
        let id: UUID
        let personName: String
        let personColor: Color
        let eventTitle: String
        let when: String
        let location: String
        let dupr: Double
        let isFree: Bool
        let tournamentTitle: String
    }

    let events: [FollowEventLite]
    var onTap: (FollowEventLite) -> Void

    // Strongly-typed initializer for HomeView's FollowEvent
    init(events: [FollowEvent], onTap: @escaping (FollowEvent) -> Void) {
        let lites = events.map {
            FollowEventLite(
                id: $0.id,
                personName: $0.personName,
                personColor: $0.personColor,
                eventTitle: $0.eventTitle,
                when: $0.when,
                location: $0.location,
                dupr: $0.dupr,
                isFree: $0.isFree,
                tournamentTitle: $0.tournamentTitle
            )
        }
        self.events = lites
        self.onTap = { lite in
            if let original = events.first(where: { $0.id == lite.id }) {
                onTap(original)
            }
        }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(events) { ev in
                    Button {
                        onTap(ev)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(ev.personColor.gradient)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Text(String(ev.personName.prefix(1)).uppercased())
                                            .font(.caption).bold()
                                            .foregroundColor(.white)
                                    )
                                Text(ev.personName.capitalized)
                                    .font(.subheadline).bold()
                            }
                            Text(ev.eventTitle)
                                .font(.subheadline)
                                .lineLimit(2)
                            HStack(spacing: 8) {
                                Label(ev.when, systemImage: "clock")
                                Label(ev.location, systemImage: "location")
                            }
                            .font(.caption)
                            .foregroundColor(.secondary)
                            HStack(spacing: 6) {
                                Text(String(format: "DUPR %.1f", ev.dupr))
                                    .font(.caption2).bold()
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(Color.blue.opacity(0.12)))
                                if ev.isFree {
                                    Text("Free")
                                        .font(.caption2).bold()
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(Color.green.opacity(0.15)))
                                }
                            }
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

// MARK: - FollowEventDetailView
struct FollowEventDetailView: View {
    // Strongly-typed now that FollowEvent is in HomeView scope
    let event: FollowEvent

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 48, weight: .semibold))
                .foregroundColor(.yellow)
            Text(event.tournamentTitle)
                .font(.title2).bold()
            Text(event.eventTitle)
                .font(.headline)
            HStack(spacing: 8) {
                Label(event.when, systemImage: "clock")
                Label(event.location, systemImage: "location")
            }
            .font(.caption)
            .foregroundColor(.secondary)

            Divider().padding(.vertical, 8)

            // Show the featured match if present in the model
            VStack(spacing: 6) {
                Text("Featured Match")
                    .font(.headline)
                Text("\(event.match.teamA.name) vs \(event.match.teamB.name)")
                    .font(.subheadline)
                Text("\(event.match.round) • \(event.match.time)\(event.match.court.map { " • \($0)" } ?? "")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))

            Spacer()
        }
        .padding()
        .navigationTitle("Event")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - PostOptionsSheet
struct PostOptionsSheet: View {
    @Binding var post: FeedPost
    var onShare: () -> Void
    var onCopyLink: () -> Void
    var onReport: () -> Void
    var onDelete: () -> Void

    var body: some View {
        List {
            Section {
                HStack {
                    Circle().fill(post.avatarColor.gradient)
                        .frame(width: 28, height: 28)
                        .overlay(Text(String(post.username.prefix(1)).uppercased()).font(.caption).bold().foregroundColor(.white))
                    Text(post.username).bold()
                }
            }
            Section {
                Button(role: .none, action: onShare) {
                    Label("Share…", systemImage: "square.and.arrow.up")
                }
                Button(action: onCopyLink) {
                    Label("Copy Link", systemImage: "link")
                }
                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
                Button(role: .destructive, action: onReport) {
                    Label("Report", systemImage: "exclamationmark.bubble")
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - SendOptionsSheet (Instagram-like)
struct SendOptionsSheet: View {
    @Binding var post: FeedPost
    var onShareSystem: () -> Void
    var onCopyLink: () -> Void
    var onSendTo: () -> Void

    @State private var search: String = ""
    @State private var selected: Set<UUID> = []

    private struct Recipient: Identifiable, Hashable {
        let id = UUID()
        let name: String
        let color: Color
        var verified: Bool = false
    }

    // Suggested and Recents (mock data)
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
            // Post preview header
            HStack(spacing: 12) {
                Circle()
                    .fill(post.avatarColor.gradient)
                    .frame(width: 36, height: 36)
                    .overlay(
                        Text(String(post.username.prefix(1)).uppercased())
                            .font(.caption).bold()
                            .foregroundColor(.white)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.username).bold().font(.subheadline)
                    Text(post.caption)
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

            // Recents list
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

                // Secondary actions (small)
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

            // Sticky bottom send bar
            VStack(spacing: 8) {
                Button {
                    onSendTo()
                } label: {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text(selected.isEmpty ? "Send" : "Send (\(selected.count))")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(selected.isEmpty)
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
        }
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

// MARK: - MissingPostFallback
struct MissingPostFallback: View {
    var onDismiss: () -> Void
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
                .font(.system(size: 44, weight: .semibold))
            Text("Post not found")
                .font(.headline)
            Button("Dismiss") { onDismiss() }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - ShareSheet (iOS)
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - SettingsHome (placeholder)
struct SettingsHome: View {
    var body: some View {
        List {
            Section("Account") {
                Label("Profile", systemImage: "person.crop.circle")
                Label("Privacy", systemImage: "lock")
            }
            Section("App") {
                Label("Notifications", systemImage: "bell.badge")
                Label("About", systemImage: "info.circle")
            }
        }
        .navigationTitle("Settings")
    }
}
