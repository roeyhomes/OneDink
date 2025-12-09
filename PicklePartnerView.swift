import SwiftUI

struct PicklePartnerView: View {
    struct Profile: Identifiable, Equatable {
        let id = UUID()
        let name: String
        let rating: String
        let bio: String
        let color: Color
    }

    enum LookingFor: String, CaseIterable, Identifiable {
        case date = "A Date"
        case networking = "Networking"
        case friends = "Friends"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .date: return "heart.fill"
            case .networking: return "briefcase.fill"
            case .friends: return "person.2.fill"
            }
        }
    }

    @State private var profiles: [Profile] = [
        .init(name: "Alex",   rating: "3.5", bio: "Consistent dinks, working on drops.", color: .blue),
        .init(name: "Jamie",  rating: "4.0", bio: "Aggressive net play, strong serves.", color: .pink),
        .init(name: "Taylor", rating: "3.0", bio: "Learning the game, great teammate.", color: .green),
        .init(name: "Riley",  rating: "4.5", bio: "Fast hands, quick reflexes.", color: .orange),
        .init(name: "Sam",    rating: "3.5", bio: "Strategic play, patient rallies.", color: .purple)
    ]

    @State private var liked: [Profile] = []
    @State private var passed: [Profile] = []

    // New: user intent
    @State private var lookingFor: LookingFor = .friends

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundGradient
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    header

                    // New: Question + options
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What are you looking for?")
                            .font(.headline)
                        LookingForChips(selection: $lookingFor)
                    }
                    .padding(.horizontal)

                    ZStack {
                        ForEach(profiles) { profile in
                            if profile == profiles.last {
                                SwipeCard(profile: profile) { action in
                                    handle(action: action, for: profile)
                                }
                                .transition(.scale.combined(with: .opacity))
                            } else {
                                Card(profile: profile)
                                    .scaleEffect(0.98)
                                    .offset(y: 8)
                                    .allowsHitTesting(false)
                            }
                        }

                        if profiles.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "checkmark.seal")
                                    .font(.system(size: 44, weight: .semibold))
                                    .foregroundColor(.green)
                                Text("You're all caught up")
                                    .font(.headline)
                                Text("Check back later for more players.")
                                    .foregroundColor(.secondary)
                                    .font(.subheadline)
                            }
                            .padding(.top, 40)
                        }
                    }
                    .animation(.spring(response: 0.35, dampingFraction: 0.85), value: profiles)

                    controls
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("pickle")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(.primary)
                        .accessibilityLabel("Pickle")
                }
            }
            .navigationTitle("Pickle Partner")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var backgroundGradient: some View {
        #if os(macOS)
        let top = Color(nsColor: .windowBackgroundColor)
        let bottom = Color(nsColor: .underPageBackgroundColor)
        #else
        let top = Color(uiColor: .systemBackground)
        let bottom = Color(uiColor: .secondarySystemBackground)
        #endif
        return LinearGradient(gradient: Gradient(colors: [top, bottom]),
                              startPoint: .top,
                              endPoint: .bottom)
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text("Pickle Partner")
                .font(.largeTitle).bold()
            Text("Swipe to find your perfect doubles partner.")
                .foregroundColor(.secondary)
                .font(.subheadline)
        }
        .padding(.top, 8)
    }

    private var controls: some View {
        HStack(spacing: 32) {
            Button {
                likeOrPassTop(.pass)
            } label: {
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 64, height: 64)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    .overlay(
                        Image(systemName: "xmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.red)
                    )
            }
            .disabled(profiles.isEmpty)

            Button {
                likeOrPassTop(.like)
            } label: {
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 64, height: 64)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    .overlay(
                        Image(systemName: "heart.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.green)
                    )
            }
            .disabled(profiles.isEmpty)
        }
        .padding(.top, 8)
    }

    enum SwipeAction {
        case like, pass
    }

    private func likeOrPassTop(_ action: SwipeAction) {
        guard let top = profiles.last else { return }
        handle(action: action, for: top)
    }

    private func handle(action: SwipeAction, for profile: Profile) {
        // In the future, you can use `lookingFor` to influence matching or telemetry.
        switch action {
        case .like:
            liked.append(profile)
        case .pass:
            passed.append(profile)
        }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            if let idx = profiles.firstIndex(of: profile) {
                profiles.remove(at: idx)
            }
        }
    }
}

private struct LookingForChips: View {
    @Binding var selection: PicklePartnerView.LookingFor

    var body: some View {
        HStack(spacing: 8) {
            ForEach(PicklePartnerView.LookingFor.allCases) { option in
                let isSelected = selection == option
                Button {
                    selection = option
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: option.icon)
                        Text(option.rawValue)
                            .font(.subheadline).bold()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule().fill(isSelected ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
                    )
                    .overlay(
                        Capsule().stroke(isSelected ? Color.accentColor : Color(.systemGray4), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(option.rawValue)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

private struct Card: View {
    let profile: PicklePartnerView.Profile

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
                Text("\(profile.rating) • \(profile.bio)")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(profile.name), rating \(profile.rating). \(profile.bio)")
    }
}

private struct SwipeCard: View {
    let profile: PicklePartnerView.Profile
    var onAction: (PicklePartnerView.SwipeAction) -> Void

    @State private var offset: CGSize = .zero
    @GestureState private var isDragging = false

    private let threshold: CGFloat = 120

    var body: some View {
        Card(profile: profile)
            .overlay(overlays, alignment: .topLeading)
            .rotationEffect(.degrees(Double(offset.width / 12)))
            .offset(x: offset.width, y: offset.height)
            .gesture(
                DragGesture()
                    .updating($isDragging) { _, state, _ in
                        state = true
                    }
                    .onChanged { value in
                        offset = value.translation
                    }
                    .onEnded { value in
                        let shouldLike = value.translation.width > threshold
                        let shouldPass = value.translation.width < -threshold

                        if shouldLike {
                            animateOffScreen(to: 1000) {
                                onAction(.like)
                            }
                        } else if shouldPass {
                            animateOffScreen(to: -1000) {
                                onAction(.pass)
                            }
                        } else {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                                offset = .zero
                            }
                        }
                    }
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: offset)
            .accessibilityAction(named: "Like") { onAction(.like) }
            .accessibilityAction(named: "Pass") { onAction(.pass) }
            .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private var overlays: some View {
        HStack {
            if offset.width > 30 {
                LabelOverlay(text: "LIKE", color: .green)
                    .transition(.opacity.combined(with: .scale))
            }
            Spacer()
            if offset.width < -30 {
                LabelOverlay(text: "NOPE", color: .red)
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .padding(16)
    }

    private func animateOffScreen(to x: CGFloat, completion: @escaping () -> Void) {
        withAnimation(.easeIn(duration: 0.2)) {
            offset = CGSize(width: x, height: offset.height)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            completion()
        }
    }
}

private struct LabelOverlay: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 28, weight: .heavy))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundColor(color)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(color, lineWidth: 4)
            )
            .rotationEffect(.degrees(-15))
            .shadow(color: color.opacity(0.3), radius: 6, x: 0, y: 4)
    }
}
