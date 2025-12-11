import SwiftUI

struct GroupsView: View {
    @EnvironmentObject private var tournaments: TournamentsStore
    @EnvironmentObject private var groupsStore: GroupsStore

    // Toggle like EventsView, but with your labels
    private enum TopMode: String, CaseIterable, Identifiable {
        case groups = "My Groups"
        case tournaments = "My Tournaments"
        var id: String { rawValue }
    }
    @State private var mode: TopMode = .groups

    // Search fields
    @State private var searchText: String = ""

    // Synthesized “group play” rows (unused now after removing suggestions)
    private struct GroupPlayItem: Identifiable {
        let id = UUID()
        let groupName: String
        let title: String
        let date: Date
        let time: String
        let joinedCount: Int
        let capacity: Int
    }

    private var allGroupPlay: [GroupPlayItem] { [] } // removed suggestions source

    private var filteredGroupPlay: [GroupPlayItem] { [] } // removed suggestions list

    // Convert GroupPlayItem to Event to reuse EventCard (not used now)
    private func eventFromGroupItem(_ item: GroupPlayItem) -> Event {
        let dateString = formattedDateAndTime(item.date, time: item.time)
        return Event(
            title: item.title,
            location: item.groupName,
            dateString: dateString,
            distanceMiles: 0.0,
            attendees: item.joinedCount,
            color: .teal,
            surface: .any,
            isFree: true,
            dupr: 0.0,
            isProTournament: false,
            hasPrizeMoney: false,
            tournamentTitle: "Group Play",
            mode: .mixed
        )
    }

    // Helper: convert a JoinedGroup into a lightweight Event for details view reuse
    private func eventFromJoinedGroup(_ g: JoinedGroup) -> Event {
        Event(
            title: "Upcoming Play",
            location: g.groupName,
            dateString: "Soon",
            distanceMiles: 0.0,
            attendees: 0,
            color: g.color,
            surface: .any,
            isFree: true,
            dupr: 0.0,
            isProTournament: false,
            hasPrizeMoney: false,
            tournamentTitle: "Group Play",
            mode: .mixed
        )
    }

    // Joined tournaments filtered from TournamentsStore by search
    private var joinedTournamentsFiltered: [Event] {
        var items = tournaments.joined
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            items = items.filter {
                $0.tournamentTitle.lowercased().contains(q) ||
                $0.title.lowercased().contains(q) ||
                $0.location.lowercased().contains(q) ||
                $0.dateString.lowercased().contains(q)
            }
        }
        items.sort { $0.dateString < $1.dateString }
        return items
    }

    // My Groups filtered from GroupsStore
    private var joinedGroupsFiltered: [JoinedGroup] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let base = groupsStore.joined
        guard !q.isEmpty else { return base }
        return base.filter { $0.groupName.lowercased().contains(q) }
    }

    // Brand dark green to match other screens’ “pickle” title
    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    // New: top-left launcher and top-right messages (match EventsView)
    @State private var showLauncher = false
    @State private var showMessages = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Segmented control (matches EventsView spacing)
                    Picker("Browse", selection: $mode) {
                        Text(TopMode.groups.rawValue).tag(TopMode.groups)
                        Text(TopMode.tournaments.rawValue).tag(TopMode.tournaments)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.top, 8)

                    // Search pill directly under the toggle
                    searchHeader
                        .padding(.horizontal)

                    // Lists
                    if mode == .tournaments {
                        LazyVStack(spacing: 12) {
                            if joinedTournamentsFiltered.isEmpty {
                                Text("No upcoming tournaments you’ve joined.")
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                            } else {
                                ForEach(joinedTournamentsFiltered) { event in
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
                    } else {
                        LazyVStack(spacing: 12) {
                            // My Groups
                            if joinedGroupsFiltered.isEmpty {
                                Text("No groups joined yet. Browse and join from Events > Groups.")
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                            } else {
                                ForEach(joinedGroupsFiltered) { g in
                                    NavigationLink {
                                        EventDetailsView(event: eventFromJoinedGroup(g))
                                    } label: {
                                        HStack(spacing: 12) {
                                            Circle()
                                                .fill(g.color.gradient)
                                                .frame(width: 48, height: 48)
                                                .overlay(
                                                    Text(String(g.groupName.prefix(1)).uppercased())
                                                        .font(.headline).bold()
                                                        .foregroundColor(.white)
                                                )
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(g.groupName)
                                                    .font(.headline)
                                                Text("Member")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            Spacer()
                                            Button {
                                                groupsStore.leave(groupName: g.groupName)
                                            } label: {
                                                Text("Leave")
                                                    .font(.caption.bold())
                                            }
                                            .buttonStyle(.bordered)
                                            .tint(.red)
                                        }
                                        .padding(12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .fill(Color(.systemBackground))
                                                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
                                        )
                                        .padding(.horizontal)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.bottom, 24)
                    }
                }
            }
            .background(
                ZStack {
                    LinearGradient(
                        colors: [Color.yellow.opacity(0.10), Color.blue.opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()

                    RadialGradient(
                        colors: [Color.blue.opacity(0.08), .clear],
                        center: .topTrailing,
                        startRadius: 10,
                        endRadius: 500
                    )
                    .ignoresSafeArea()
                    RadialGradient(
                        colors: [Color.yellow.opacity(0.08), .clear],
                        center: .bottomLeading,
                        startRadius: 10,
                        endRadius: 500
                    )
                    .ignoresSafeArea()
                }
            )
            .navigationBarTitleDisplayMode(.inline)
            // Contextual title (still set for back stacks; principal item overrides visual title)
            .navigationTitle(mode == .tournaments ? "My Tournaments" : "My Groups")
            .onAppear {
                // Seed a couple tournaments so the view isn’t empty the first time
                if tournaments.joined.isEmpty {
                    let samples = Event.sample.prefix(2)
                    samples.forEach { tournaments.join($0) }
                }
            }
            .toolbar {
                // Centered brand title like other tabs
                ToolbarItem(placement: .principal) {
                    Text("OneDink")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("OneDink")
                }
                // Top-left: launcher (matches EventsView)
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showLauncher = true
                    } label: {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .accessibilityLabel("Explore Pages")
                }
                // Top-right: messages (matches EventsView)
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
            .fullScreenCover(isPresented: $showLauncher) {
                AllPagesLauncher(isPresented: $showLauncher)
            }
            .navigationDestination(isPresented: $showMessages) {
                MessagesView()
            }
        }
    }

    // MARK: - Header sections

    private var searchHeader: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField(mode == .tournaments ? "Search tournaments" : "Search groups", text: $searchText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
    }

    // Helpers

    private func formattedDateAndTime(_ date: Date, time: String) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) {
            return "Today \(time)"
        } else if cal.isDateInTomorrow(date) {
            return "Tomorrow \(time)"
        } else {
            let df = DateFormatter()
            df.dateFormat = "E h:mm a"
            return "\(df.string(from: date))"
        }
    }
}

