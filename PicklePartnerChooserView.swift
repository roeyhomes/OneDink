// PicklePartnerChooserView.swift
import SwiftUI

struct PicklePartnerChooserView: View {
    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                header

                VStack(spacing: 12) {
                    NavigationLink {
                        DinkDatingView()
                    } label: {
                        ChooserCard(title: "A Date", subtitle: "Find a partner beyond the court", icon: "heart.fill", tint: .pink)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        PickleNetworkingView()
                    } label: {
                        ChooserCard(title: "Networking", subtitle: "Meet players for career and connections", icon: "briefcase.fill", tint: .teal)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        PickleFriendsView()
                    } label: {
                        ChooserCard(title: "Friends", subtitle: "Make new friends to play with", icon: "person.2.fill", tint: .green)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal)

                Spacer()
            }
            .navigationTitle("Pickle Partner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("OneDink")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("OneDink")
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("What are you looking for?")
                .font(.title2).bold()
            Text("Choose a vibe to get started")
                .foregroundColor(.secondary)
        }
        .padding(.top, 8)
    }
}

private struct ChooserCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(tint.opacity(0.15))
                    .frame(width: 56, height: 56)
                Image(systemName: icon)
                    .foregroundColor(tint)
                    .font(.system(size: 24, weight: .bold))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
    }
}
