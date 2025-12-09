import SwiftUI

// Shared models (moved out of HomeView) so multiple views can use them
struct FeedComment: Identifiable, Equatable {
    let id = UUID()
    var username: String
    var text: String
    var timeAgo: String
}

struct FeedPost: Identifiable, Equatable {
    let id = UUID()
    var username: String
    var avatarColor: Color
    var imageColor: Color
    var liked: Bool
    var likes: Int
    var caption: String
    var timeAgo: String
    var comments: [FeedComment]
    var isSaved: Bool = false

    static let sample: [FeedPost] = [
        .init(
            username: "alex",
            avatarColor: .blue,
            imageColor: .blue.opacity(0.4),
            liked: false,
            likes: 128,
            caption: "Early morning dinks. Footwork felt great today!",
            timeAgo: "2h",
            comments: [
                FeedComment(username: "jamie", text: "Let’s run it back tomorrow!", timeAgo: "1h"),
                FeedComment(username: "taylor", text: "Footwork looked sharp 🔥", timeAgo: "45m")
            ]
        ),
        .init(
            username: "jamie",
            avatarColor: .pink,
            imageColor: .pink.opacity(0.4),
            liked: true,
            likes: 452,
            caption: "Tournament prep — serves on point. Who’s in this weekend?",
            timeAgo: "5h",
            comments: [
                FeedComment(username: "alex", text: "I’m in!", timeAgo: "4h"),
                FeedComment(username: "riley", text: "Let’s team up!", timeAgo: "3h")
            ]
        ),
        .init(
            username: "taylor",
            avatarColor: .green,
            imageColor: .green.opacity(0.4),
            liked: false,
            likes: 76,
            caption: "New paddle day. Soft hands, big smiles.",
            timeAgo: "1d",
            comments: [
                FeedComment(username: "sam", text: "How’s the touch around the net?", timeAgo: "20h")
            ]
        )
    ]
}

@MainActor
final class FeedStore: ObservableObject {
    @Published var posts: [FeedPost] = FeedPost.sample

    var savedPosts: [FeedPost] {
        posts.filter { $0.isSaved }
    }

    func toggleSave(for postID: UUID) {
        guard let idx = posts.firstIndex(where: { $0.id == postID }) else { return }
        posts[idx].isSaved.toggle()
    }

    func addComment(_ text: String, to postID: UUID) {
        guard let idx = posts.firstIndex(where: { $0.id == postID }) else { return }
        let new = FeedComment(username: "you", text: text, timeAgo: "now")
        posts[idx].comments.append(new)
    }

    func deletePost(_ postID: UUID) {
        posts.removeAll { $0.id == postID }
    }
}
