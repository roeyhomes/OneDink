import SwiftUI

struct GroupsView: View {
    @State private var searchText: String = ""
    @State private var groups: [Group] = Group.sample
    @State private var myGroups: [Group] = Group.sample.filter { $0.isMember }
    @State private var showCreateSheet: Bool = false
    @State private var showMyGroups: Bool = false

    // iOS 16-compatible typed navigation
    private enum Route: Hashable {
        case myGroups
        case group(UUID)
        case chat(String) // Chat detail titled with group name
        case game(groupID: UUID, gameID: UUID)
    }
    @State private var path: [Route] = []

    // Brand dark green to match other pages
    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 8) {
                searchAndFilterRow

                if !myGroups.isEmpty {
                    myGroupsChips
                }

                GroupsListSection(
                    groups: filteredGroups,
                    onTap: { (id: UUID) in
                        path.append(.group(id))
                    },
                    onPrimary: { (g: Group) in
                        toggleMembership(for: g)
                    }
                )
            }
            .toolbar {
                // Dark green "pickle" title centered in the navigation bar
                ToolbarItem(placement: .principal) {
                    Text("pickle")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("Pickle")
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showMyGroups = true
                    } label: {
                        Label("My Groups", systemImage: "person.3")
                    }
                    .accessibilityLabel("My Groups")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCreateSheet = true
                    } label: {
                        Label("Create", systemImage: "plus.circle")
                    }
                    .accessibilityLabel("Create Group")
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateGroupSheet { newGroup in
                    groups.insert(newGroup, at: 0)
                    if newGroup.isMember {
                        myGroups.insert(newGroup, at: 0)
                    }
                }
                .presentationDetents([.medium, .large])
            }
            .navigationDestination(isPresented: $showMyGroups) {
                MyGroupsView()
            }
            // iOS 16-compatible typed destination
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .myGroups:
                    MyGroupsView()
                case .group(let id):
                    if let idx = groups.firstIndex(where: { $0.id == id }) {
                        GroupDetailView(
                            group: groups[idx],
                            onJoinLeave: {
                                let g = groups[idx]
                                toggleMembership(for: g)
                            },
                            onMessage: {
                                path.append(.chat(groups[idx].name))
                            },
                            onToggleJoinGame: { gameID in
                                toggleJoinGame(in: id, gameID: gameID)
                            },
                            onSelectGame: { gameID in
                                path.append(.game(groupID: id, gameID: gameID))
                            }
                        )
                    } else {
                        Text("Group not found")
                            .navigationTitle("Group")
                            .navigationBarTitleDisplayMode(.inline)
                    }
                case .chat(let title):
                    ChatDetailView(conversationTitle: title)
                case .game(let groupID, let gameID):
                    if let gIdx = groups.firstIndex(where: { $0.id == groupID }),
                       let game = groups[gIdx].games.first(where: { $0.id == gameID }) {
                        GameDetailView(
                            groupName: groups[gIdx].name,
                            game: game,
                            onToggleJoin: {
                                toggleJoinGame(in: groupID, gameID: gameID)
                                // Refresh local reference by re-reading from groups after mutation
                            }
                        )
                    } else {
                        Text("Game not found")
                            .navigationTitle("Game")
                            .navigationBarTitleDisplayMode(.inline)
                    }
                }
            }
        }
    }

    // MARK: - Header rows

    private var searchAndFilterRow: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search groups", text: $searchText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))

            Button {
                // Placeholder for future filters
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 18, weight: .semibold))
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Filters")
        }
        .padding(.horizontal)
    }

    private var myGroupsChips: some View {
        // Convert to Array to avoid SubSequence generic inference on older toolchains
        let chips: [Group] = Array(myGroups.prefix(12))
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(chips) { group in
                    Button {
                        path.append(.group(group.id))
                    } label: {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(group.color.gradient)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Text(group.initials)
                                        .font(.caption2).bold()
                                        .foregroundColor(.white)
                                )
                            Text(group.name)
                                .font(.footnote).bold()
                                .foregroundColor(.primary)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(Color(.systemGray6))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 4)
        }
    }

    // MARK: - Derived data

    private var filteredGroups: [Group] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return groups }
        return groups.filter { (g: Group) in
            g.name.lowercased().contains(q) || g.description.lowercased().contains(q)
        }
    }

    // MARK: - Actions

    private func toggleMembership(for group: Group) {
        guard let idx = groups.firstIndex(where: { $0.id == group.id }) else { return }
        var g = groups[idx]

        switch g.membershipState {
        case .notMember:
            g.membershipState = .requested
        case .requested:
            g.membershipState = .member
            g.isMember = true
        case .member:
            g.membershipState = .notMember
            g.isMember = false
        }

        groups[idx] = g
        myGroups = groups.filter { $0.isMember }
    }

    // Toggle join for a specific game and update counts
    private func toggleJoinGame(in groupID: UUID, gameID: UUID) {
        guard let gIdx = groups.firstIndex(where: { $0.id == groupID }) else { return }
        var group = groups[gIdx]
        guard let gameIndex = group.games.firstIndex(where: { $0.id == gameID }) else { return }
        var game = group.games[gameIndex]

        if game.joined {
            game.joined = false
            game.joinedCount = max(0, game.joinedCount - 1)
        } else if game.joinedCount < game.capacity {
            game.joined = true
            game.joinedCount += 1
        }

        group.games[gameIndex] = game
        groups[gIdx] = group
    }
}

// Lightweight member model for demo
private struct Member: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let color: Color
}

// Lightweight game model for upcoming games
private struct Game: Identifiable, Hashable {
    let id = UUID()
    var date: Date
    var title: String
    var time: String
    var joinedCount: Int
    var capacity: Int
    var joined: Bool
}

// Demo model
private struct Group: Identifiable, Equatable, Hashable {
    enum MembershipState: Hashable {
        case notMember, requested, member
    }

    let id = UUID()
    var name: String
    var description: String
    var membersCount: Int
    var lastActivity: String
    var color: Color
    var isMember: Bool
    var membershipState: MembershipState
    var members: [Member] // concrete members list
    var games: [Game]     // upcoming games calendar entries

    var initials: String {
        let parts = name.split(separator: " ")
        let first = parts.first?.first.map(String.init) ?? ""
        let second = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (first + second).uppercased()
    }

    static let sampleMembers: [Member] = [
        Member(name: "Alex", color: .blue),
        Member(name: "Jamie", color: .pink),
        Member(name: "Taylor", color: .green),
        Member(name: "Riley", color: .orange),
        Member(name: "Sam", color: .purple),
        Member(name: "Avery", color: .mint),
        Member(name: "Jordan", color: .indigo),
        Member(name: "Casey", color: .teal)
    ]

    static func demoGames(offsetDays: [Int]) -> [Game] {
        let titles = ["Round Robin", "Ladder Night", "Drills & Skills", "Doubles Scrimmage", "Beginner Clinic"]
        return offsetDays.map { d in
            Game(
                date: Calendar.current.date(byAdding: .day, value: d, to: Date()) ?? Date(),
                title: titles.randomElement()!,
                time: ["7:00 AM", "9:30 AM", "6:00 PM", "7:30 PM"].randomElement()!,
                joinedCount: Int.random(in: 2...8),
                capacity: Int.random(in: 8...16),
                joined: Bool.random()
            )
        }
    }

    static let sample: [Group] = [
        .init(
            name: "Morning Dinkers",
            description: "Daily drills and friendly games.",
            membersCount: 128,
            lastActivity: "2h",
            color: .green,
            isMember: true,
            membershipState: .member,
            members: Array(sampleMembers.prefix(6)),
            games: demoGames(offsetDays: [0,1,3,5])
        ),
        .init(
            name: "Weekend Warriors",
            description: "Tournaments, ladders, and meetups.",
            membersCount: 342,
            lastActivity: "5h",
            color: .blue,
            isMember: false,
            membershipState: .notMember,
            members: sampleMembers.shuffled(),
            games: demoGames(offsetDays: [2,4,6])
        ),
        .init(
            name: "Beginners Club",
            description: "Learn rules, scoring, and techniques.",
            membersCount: 76,
            lastActivity: "1d",
            color: .orange,
            isMember: false,
            membershipState: .notMember,
            members: Array(sampleMembers.prefix(4)),
            games: demoGames(offsetDays: [1,7,10])
        ),
        .init(
            name: "Lefties Only",
            description: "Left-handed strategies and fun.",
            membersCount: 59,
            lastActivity: "3d",
            color: .purple,
            isMember: false,
            membershipState: .requested,
            members: Array(sampleMembers.suffix(5)),
            games: demoGames(offsetDays: [0,2,3,8])
        ),
        .init(
            name: "Doubles Strategy",
            description: "Rotations, stacking, and communication.",
            membersCount: 210,
            lastActivity: "4h",
            color: .pink,
            isMember: true,
            membershipState: .member,
            members: sampleMembers,
            games: demoGames(offsetDays: [1,2,5,9])
        ),
        .init(
            name: "Advanced Play 4.0+",
            description: "High-level drills and scrimmages.",
            membersCount: 98,
            lastActivity: "8h",
            color: .teal,
            isMember: false,
            membershipState: .notMember,
            members: Array(sampleMembers.prefix(7)),
            games: demoGames(offsetDays: [3,6,12])
        )
    ]
}

private struct GroupsListSection: View {
    let groups: [Group]
    var onTap: (UUID) -> Void
    var onPrimary: (Group) -> Void

    var body: some View {
        List {
            ForEach(groups) { (group: Group) in
                GroupCard(group: group, onTap: {
                    onTap(group.id)
                }, onPrimary: {
                    onPrimary(group)
                })
                .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
    }
}

private struct GroupCard: View {
    let group: Group
    var onTap: () -> Void
    var onPrimary: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(group.color.gradient)
                        .frame(width: 48, height: 48)
                    Text(group.initials)
                        .font(.headline).bold()
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(group.name)
                        .font(.headline)
                        .lineLimit(1)

                    Text(group.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Label("\(group.membersCount)", systemImage: "person.3")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("•")
                            .foregroundColor(.secondary)
                        Text("Active \(group.lastActivity) ago")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                GroupPrimaryButton(state: group.membershipState, action: onPrimary)
            }

            HStack(spacing: 16) {
                Button {
                    onTap()
                } label: {
                    Label("View", systemImage: "chevron.right.circle")
                        .font(.caption)
                }
                .buttonStyle(.borderless)

                Button {
                } label: {
                    Label("Message", systemImage: "bubble.left.and.bubble.right")
                        .font(.caption)
                }
                .buttonStyle(.borderless)

                Spacer()
            }
            .padding(.leading, 60)
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
        )
    }
}

private struct GroupPrimaryButton: View {
    let state: Group.MembershipState
    var action: () -> Void

    var body: some View {
        switch state {
        case .notMember:
            Button(action: action) {
                Text("Join")
                    .font(.subheadline).bold()
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
        case .requested:
            Button(action: action) {
                Text("Requested")
                    .font(.subheadline).bold()
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.bordered)
            .tint(.orange)
        case .member:
            Menu {
                Button("Leave Group", role: .destructive, action: action)
            } label: {
                Label("Member", systemImage: "checkmark.seal.fill")
                    .font(.subheadline).bold()
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(
                        Capsule().fill(Color.green.opacity(0.15))
                    )
            }
        }
    }
}

private struct CreateGroupSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var description: String = ""
    @State private var color: Color = .blue
    @State private var isPrivate: Bool = false
    var onCreate: (Group) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Group Name", text: $name)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                    Toggle("Private Group", isOn: $isPrivate)
                    ColorPicker("Color", selection: $color)
                }
            }
            .navigationTitle("Create Group")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let group = Group(
                            name: name.isEmpty ? "New Group" : name,
                            description: description.isEmpty ? "Group description" : description,
                            membersCount: Int.random(in: 1...500),
                            lastActivity: "now",
                            color: color,
                            isMember: true,
                            membershipState: .member,
                            members: Group.sampleMembers.shuffled().prefix(Int.random(in: 3...8)).map { $0 },
                            games: Group.demoGames(offsetDays: [0,2,4,7])
                        )
                        onCreate(group)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// Group Details with Members + Message + Upcoming Games calendar
private struct GroupDetailView: View {
    let group: Group
    var onJoinLeave: () -> Void
    var onMessage: () -> Void
    var onToggleJoinGame: (UUID) -> Void
    var onSelectGame: (UUID) -> Void

    @State private var isMembersCollapsed: Bool = true

    // Break up the computation with explicit types to help the compiler
    private var gamesByDay: [(day: Date, games: [Game])] {
        let calendar: Calendar = Calendar.current
        let grouped: [Date: [Game]] = Dictionary(grouping: group.games) { (game: Game) -> Date in
            calendar.startOfDay(for: game.date)
        }

        var result: [(day: Date, games: [Game])] = []
        result.reserveCapacity(grouped.count)

        for (day, games) in grouped {
            let sortedGames: [Game] = games.sorted { (lhs: Game, rhs: Game) -> Bool in
                lhs.date < rhs.date
            }
            result.append((day: day, games: sortedGames))
        }

        result.sort { (a: (day: Date, games: [Game]), b: (day: Date, games: [Game])) -> Bool in
            a.day < b.day
        }
        return result
    }

    var body: some View {
        List {
            HeaderSection(group: group)
            AboutSection(text: group.description)

            // Collapsible Members section
            Section {
                DisclosureGroup(isExpanded: Binding(get: { !isMembersCollapsed }, set: { isExpanded in
                    isMembersCollapsed = !isExpanded
                })) {
                    MembersList(members: group.members)
                } label: {
                    HStack {
                        Text("Members")
                        Spacer()
                        Text("\(group.members.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            GamesSection(
                gamesByDay: gamesByDay,
                onToggleJoinGame: onToggleJoinGame,
                onSelectGame: onSelectGame
            )
            ActionsSection(membershipState: group.membershipState, onJoinLeave: onJoinLeave, onMessage: onMessage)
        }
        .navigationTitle("Group")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Extracted sections to reduce type-checker load

private struct HeaderSection: View {
    let group: Group
    var body: some View {
        Section {
            HStack(spacing: 12) {
                Circle()
                    .fill(group.color.gradient)
                    .frame(width: 56, height: 56)
                    .overlay(
                        Text(group.initials)
                            .font(.headline).bold()
                            .foregroundColor(.white)
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(group.name).font(.headline)
                    Text("\(group.membersCount) members • Active \(group.lastActivity) ago")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
        }
    }
}

private struct AboutSection: View {
    let text: String
    var body: some View {
        Section("About") {
            Text(text)
        }
    }
}

private struct MembersList: View {
    let members: [Member]
    var body: some View {
        if members.isEmpty {
            Text("No members yet")
                .foregroundColor(.secondary)
        } else {
            ForEach(members) { (m: Member) in
                HStack(spacing: 12) {
                    Circle()
                        .fill(m.color.gradient)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Text(String(m.name.prefix(1)).uppercased())
                                .font(.caption).bold()
                                .foregroundColor(.white)
                        )
                    Text(m.name)
                        .font(.subheadline).bold()
                    Spacer()
                }
                .padding(.vertical, 2)
            }
        }
    }
}

private struct GamesSection: View {
    let gamesByDay: [(day: Date, games: [Game])]
    var onToggleJoinGame: (UUID) -> Void
    var onSelectGame: (UUID) -> Void

    var body: some View {
        SwiftUI.Group {
            if !gamesByDay.isEmpty {
                ForEach(gamesByDay, id: \.day) { element in
                    Section(header: Text(element.day, style: .date)) {
                        ForEach(element.games) { (game: Game) in
                            Button {
                                onSelectGame(game.id)
                            } label: {
                                GameRow(game: game, onToggleJoin: { onToggleJoinGame(game.id) })
                                    .padding(.vertical, 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}

private struct GameRow: View {
    let game: Game
    var onToggleJoin: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(game.title)
                    .font(.subheadline).bold()
                Text(game.time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("\(game.joinedCount)/\(game.capacity)")
                .font(.caption).bold()
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color(.systemGray6)))
            Button {
                onToggleJoin()
            } label: {
                Text(game.joined ? "Joined" : "Join")
                    .font(.caption).bold()
            }
            .buttonStyle(.borderedProminent)
            .tint(game.joined ? .gray : .accentColor)
        }
    }
}

private struct ActionsSection: View {
    let membershipState: Group.MembershipState
    var onJoinLeave: () -> Void
    var onMessage: () -> Void

    var body: some View {
        Section("Actions") {
            switch membershipState {
            case .notMember:
                Button("Join Group", action: onJoinLeave)
            case .requested:
                Button("Cancel Request", action: onJoinLeave)
            case .member:
                Button("Leave Group", role: .destructive, action: onJoinLeave)
            }
            Button {
                onMessage()
            } label: {
                Label("Message", systemImage: "bubble.left.and.bubble.right")
            }
        }
    }
}

// MARK: - Game Detail

private struct GameDetailView: View {
    let groupName: String
    let game: Game
    var onToggleJoin: () -> Void

    private var dateString: String {
        DateFormatter.localizedString(from: game.date, dateStyle: .full, timeStyle: .none)
    }

    var body: some View {
        List {
            Section(header: Text("Event")) {
                Text(game.title).bold()
                HStack {
                    Label("Group", systemImage: "person.3")
                    Spacer()
                    Text(groupName)
                }
                HStack {
                    Label("Date", systemImage: "calendar")
                    Spacer()
                    Text(dateString)
                }
                HStack {
                    Label("Time", systemImage: "clock")
                    Spacer()
                    Text(game.time)
                }
            }
            Section(header: Text("Capacity")) {
                HStack {
                    Label("Players", systemImage: "person.3")
                    Spacer()
                    Text("\(game.joinedCount)/\(game.capacity)")
                        .bold()
                }
                Button(action: onToggleJoin) {
                    Text(game.joined ? "Leave" : "Join")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(game.joined ? .gray : .accentColor)
            }
        }
        .navigationTitle("Event")
        .navigationBarTitleDisplayMode(.inline)
    }
}
