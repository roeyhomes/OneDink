// PickleNetworkingView.swift
import SwiftUI

struct PickleNetworkingView: View {
    struct Profile: Identifiable, Equatable {
        let id = UUID()
        let name: String
        let role: String
        let bio: String
        let color: Color
    }

    @State private var profiles: [Profile] = [
        .init(name: "Jordan", role: "Product Manager", bio: "Building sports apps, love ladders.", color: .teal),
        .init(name: "Casey", role: "Coach", bio: "Clinics on weekends, open to collabs.", color: .blue),
        .init(name: "Morgan", role: "Founder", bio: "Pickle startup. Let’s connect.", color: .indigo)
    ]

    @State private var offset: CGSize = .zero
    @State private var showMatch: Profile?
    @State private var goToChat = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(uiColor: .systemBackground), Color(uiColor: .secondarySystemBackground)],
                               startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

                VStack(spacing: 16) {
                    VStack(spacing: 4) {
                        Text("Networking")
                            .font(.largeTitle).bold()
                        Text("Swipe to meet players and pros")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                    }
                    .padding(.top, 8)

                    ZStack {
                        ForEach(profiles) { p in
                            if p == profiles.last {
                                NetworkingCard(profile: p)
                                    .rotationEffect(.degrees(Double(offset.width / 12)))
                                    .offset(x: offset.width, y: offset.height)
                                    .gesture(
                                        DragGesture()
                                            .onChanged { offset = $0.translation }
                                            .onEnded { end in
                                                if end.translation.width > 120 {
                                                    like(p)
                                                } else if end.translation.width < -120 {
                                                    pass(p)
                                                } else {
                                                    withAnimation(.spring()) { offset = .zero }
                                                }
                                            }
                                    )
                                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: offset)
                            } else {
                                NetworkingCard(profile: p)
                                    .scaleEffect(0.98)
                                    .offset(y: 8)
                                    .allowsHitTesting(false)
                            }
                        }
                        if profiles.isEmpty {
                            Text("You're all caught up")
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .padding(.top, 40)
                        }
                    }

                    HStack(spacing: 32) {
                        CircleButton(system: "xmark", color: .red) { passTop() }
                            .disabled(profiles.isEmpty)
                        CircleButton(system: "hand.thumbsup.fill", color: .green) { likeTop() }
                            .disabled(profiles.isEmpty)
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Networking")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $showMatch) { prof in
                MatchSheet(name: prof.name, subtitle: prof.role, onMessage: {
                    goToChat = true
                })
                .presentationDetents([.medium])
            }
            .navigationDestination(isPresented: $goToChat) {
                ChatDetailView(conversationTitle: showMatch?.name ?? "Chat")
            }
        }
    }

    private func likeTop() { guard let last = profiles.last else { return }; like(last) }
    private func passTop() { guard let last = profiles.last else { return }; pass(last) }

    private func like(_ p: Profile) {
        withAnimation(.easeIn(duration: 0.2)) { offset = CGSize(width: 1000, height: 0) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            remove(p)
            if Bool.random() { showMatch = p } // simulate a match
            offset = .zero
        }
    }

    private func pass(_ p: Profile) {
        withAnimation(.easeIn(duration: 0.2)) { offset = CGSize(width: -1000, height: 0) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            remove(p)
            offset = .zero
        }
    }

    private func remove(_ p: Profile) {
        if let i = profiles.firstIndex(of: p) { profiles.remove(at: i) }
    }
}

private struct NetworkingCard: View {
    let profile: PickleNetworkingView.Profile

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 20)
                .fill(profile.color.gradient)
                .frame(maxWidth: .infinity)
                .frame(height: 420)
                .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 8)

            VStack(alignment: .leading, spacing: 6) {
                Text(profile.name)
                    .font(.title).bold()
                    .foregroundColor(.white)
                Text("\(profile.role) • \(profile.bio)")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(profile.name), \(profile.role). \(profile.bio)")
    }
}

private struct CircleButton: View {
    let system: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(Color(.systemBackground))
                .frame(width: 64, height: 64)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                .overlay(
                    Image(systemName: system)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(color)
                )
        }
        .buttonStyle(.plain)
    }
}

private struct MatchSheet: View {
    let name: String
    let subtitle: String
    var onMessage: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "hand.thumbsup.fill")
                .font(.system(size: 44, weight: .semibold))
                .foregroundColor(.green)
            Text("It's a match!")
                .font(.title2).bold()
            Text("\(name) • \(subtitle)")
                .foregroundColor(.secondary)
            Button("Message") { onMessage() }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
