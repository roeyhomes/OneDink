import SwiftUI

struct SavedPostsView: View {
    @EnvironmentObject private var feed: FeedStore

    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        List {
            if feed.savedPosts.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "bookmark")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundColor(.secondary)
                    Text("No saved posts")
                        .font(.headline)
                    Text("Tap the bookmark on any post to save it here.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 40)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            } else {
                ForEach(feed.savedPosts) { post in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Circle()
                                .fill(post.avatarColor.gradient)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Text(String(post.username.prefix(1)).uppercased())
                                        .font(.caption).bold()
                                        .foregroundColor(.white)
                                )
                            Text(post.username).bold()
                            Spacer()
                            Button {
                                feed.toggleSave(for: post.id)
                            } label: {
                                Image(systemName: "bookmark.fill")
                                    .foregroundColor(.primary)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Unsave")
                        }
                        .padding(.horizontal, 2)

                        Rectangle()
                            .fill(post.imageColor.gradient)
                            .frame(height: 200)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 36, weight: .light))
                                    .foregroundColor(.white.opacity(0.7))
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Text(post.caption)
                            .font(.subheadline)

                        HStack(spacing: 12) {
                            Label("\(post.likes)", systemImage: "heart")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(post.timeAgo.uppercased())
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    }
                    .padding(.vertical, 8)
                    .listRowSeparator(.hidden)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Saved Posts")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("pickle")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(brandDarkGreen)
                    .accessibilityLabel("Pickle")
            }
        }
    }
}
