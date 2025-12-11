import SwiftUI
import CoreLocation

enum Scope: String, CaseIterable, Identifiable {
    case all = "All"
    case mens = "Men's"
    case womens = "Women's"
    case mixed = "Mixed"
    var id: String { rawValue }
}

enum Sort: String, CaseIterable {
    case distance = "Distance"
    case soonest = "Soonest"
    case popular = "Popular"
    var title: String { rawValue }
}

// Cost tri-state for filters
enum CostFilter: String, CaseIterable, Identifiable {
    case any = "Any"
    case freeOnly = "Free"
    case paidOnly = "Paid"
    var id: String { rawValue }
}

// New: simple play mode for events
enum PlayMode: String, CaseIterable, Identifiable {
    case mens = "Men's"
    case womens = "Women's"
    case mixed = "Mixed"
    var id: String { rawValue }
}

struct Event: Identifiable {
    let id = UUID()
    let title: String
    let location: String
    let dateString: String
    let distanceMiles: Double
    let attendees: Int
    let color: Color
    // For filtering demo
    var surface: EventSurface = .outdoor
    var isFree: Bool = true

    // New fields for extended filtering
    var dupr: Double
    var isProTournament: Bool
    var hasPrizeMoney: Bool

    // New: tournament grouping
    var tournamentTitle: String

    // New: play mode for scope filtering
    var mode: PlayMode

    static let sample: [Event] = [
        .init(title: "Round Robin",
              location: "Civic Center Courts",
              dateString: "Today 6:00 PM",
              distanceMiles: 1.2,
              attendees: 24,
              color: .green,
              surface: .outdoor,
              isFree: true,
              dupr: 3.5,
              isProTournament: false,
              hasPrizeMoney: false,
              tournamentTitle: "Civic Center Open",
              mode: .mens),
        .init(title: "Beginner Clinic",
              location: "Maple Park",
              dateString: "Tomorrow 9:00 AM",
              distanceMiles: 3.4,
              attendees: 12,
              color: .blue,
              surface: .indoor,
              isFree: false,
              dupr: 2.5,
              isProTournament: false,
              hasPrizeMoney: false,
              tournamentTitle: "Maple Park Classic",
              mode: .womens),
        .init(title: "Doubles Ladder",
              location: "Sunset Rec",
              dateString: "Sat 10:00 AM",
              distanceMiles: 5.7,
              attendees: 36,
              color: .orange,
              surface: .outdoor,
              isFree: true,
              dupr: 4.2,
              isProTournament: true,
              hasPrizeMoney: true,
              tournamentTitle: "Civic Center Open",
              mode: .mixed)
    ]
}

// MARK: - Filters

enum EventSurface: String, CaseIterable, Identifiable {
    case any = "Any"
    case indoor = "Indoor"
    case outdoor = "Outdoor"
    var id: String { rawValue }
}

struct EventsFilter: Equatable {
    var surface: EventSurface = .any
    var minAttendees: Double = 0

    // Existing free-only replaced by tri-state cost filter
    var cost: CostFilter = .any

    // New: Location contains query
    var locationQuery: String = ""

    // New: Max distance filter (toggle + value)
    var useMaxDistance: Bool = false
    var maxDistance: Double = 10 // miles

    // New: DUPR range
    var duprMin: Double = 2.0
    var duprMax: Double = 6.0

    // New: Professional tournaments and prize money toggles
    var proOnly: Bool = false
    var prizeMoneyOnly: Bool = false

    static var `default`: EventsFilter { EventsFilter() }

    var hasAnyActive: Bool {
        surface != .any
        || minAttendees > 0
        || cost != .any
        || !locationQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        || (useMaxDistance && maxDistance < 1000)
        || duprMin > 2.0 || duprMax < 6.0
        || proOnly
        || prizeMoneyOnly
    }
}

// MARK: - Redesigned Full-Screen Filter

struct EventsFilterSheet: View {
    @Binding var filter: EventsFilter
    @Environment(\.dismiss) private var dismiss

    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        NavigationStack {
            ZStack {
                // Rich background
                LinearGradient(
                    colors: [Color.yellow.opacity(0.15), Color.blue.opacity(0.15)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        // Cards
                        FilterCard(title: "Surface", icon: "square.2.layers.3d.top.filled", tint: .teal) {
                            Picker("", selection: $filter.surface) {
                                ForEach(EventSurface.allCases) { s in
                                    Text(s.rawValue).tag(s)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        FilterCard(title: "Location", icon: "mappin.and.ellipse", tint: .red) {
                            VStack(spacing: 12) {
                                HStack(spacing: 8) {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(.secondary)
                                    TextField("Location contains", text: $filter.locationQuery)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled(true)
                                }
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))

                                Toggle(isOn: $filter.useMaxDistance) {
                                    HStack {
                                        Image(systemName: "location")
                                            .foregroundColor(.secondary)
                                        Text("Limit by distance")
                                    }
                                }

                                if filter.useMaxDistance {
                                    ValueSliderRow(
                                        title: "Max distance",
                                        valueText: "\(Int(filter.maxDistance)) mi"
                                    )
                                    Slider(value: $filter.maxDistance, in: 1...100, step: 1)
                                }
                            }
                        }

                        FilterCard(title: "DUPR Level", icon: "chart.bar.doc.horizontal", tint: .purple) {
                            VStack(spacing: 12) {
                                ValueSliderRow(
                                    title: "Minimum",
                                    valueText: String(format: "%.1f", filter.duprMin)
                                )
                                Slider(value: $filter.duprMin, in: 2.0...filter.duprMax, step: 0.1)

                                ValueSliderRow(
                                    title: "Maximum",
                                    valueText: String(format: "%.1f", filter.duprMax)
                                )
                                Slider(value: $filter.duprMax, in: filter.duprMin...6.0, step: 0.1)
                            }
                        }

                        FilterCard(title: "Attendees", icon: "person.3.fill", tint: .blue) {
                            VStack(spacing: 12) {
                                ValueSliderRow(
                                    title: "Min attendees",
                                    valueText: "\(Int(filter.minAttendees))"
                                )
                                Slider(value: $filter.minAttendees, in: 0...100, step: 5)
                            }
                        }

                        FilterCard(title: "Cost", icon: "creditcard.fill", tint: .orange) {
                            Picker("", selection: $filter.cost) {
                                ForEach(CostFilter.allCases) { c in
                                    Text(c.rawValue).tag(c)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        FilterCard(title: "Tournaments", icon: "trophy.fill", tint: .yellow) {
                            VStack(spacing: 12) {
                                Toggle(isOn: $filter.proOnly) {
                                    HStack {
                                        Image(systemName: "star.fill")
                                            .foregroundColor(.secondary)
                                        Text("Professional tournaments only")
                                    }
                                }
                                Toggle(isOn: $filter.prizeMoneyOnly) {
                                    HStack {
                                        Image(systemName: "dollarsign.circle.fill")
                                            .foregroundColor(.secondary)
                                        Text("Prize money only")
                                    }
                                }
                            }
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 120) // leave space for bottom button
                }

                // Sticky bottom Apply button
                VStack {
                    Spacer()
                    VStack(spacing: 10) {
                        Button {
                            dismiss()
                        } label: {
                            HStack {
                                Image(systemName: "line.3.horizontal.decrease.circle")
                                Text("Apply Filters")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)

                        Button(role: .none) {
                            filter = .default
                        } label: {
                            Text("Reset")
                                .font(.subheadline).bold()
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal)
                    .padding(.bottom, 12)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 20, weight: .bold))
                    }
                    .accessibilityLabel("Close")
                }
                ToolbarItem(placement: .principal) {
                    Text("pickle")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("Pickle")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if filter.hasAnyActive {
                        Button("Reset") {
                            filter = .default
                        }
                        .font(.subheadline).bold()
                    }
                }
            }
        }
    }
}

// Reusable card container
private struct FilterCard<Content: View>: View {
    let title: String
    let icon: String
    let tint: Color
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(tint.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .foregroundColor(tint)
                }
                Text(title)
                    .font(.subheadline).bold()
                Spacer()
            }
            content
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.black.opacity(0.05), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
    }
}

private struct ValueSliderRow: View {
    let title: String
    let valueText: String

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(valueText)
                .foregroundColor(.secondary)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color(.systemGray6)))
        }
    }
}

// MARK: - New: Browse Mode (Tournaments / Groups)
private enum BrowseMode: String, CaseIterable, Identifiable {
    case tournaments = "Tournaments"
    case groups = "Groups"
    var id: String { rawValue }
}

// MARK: - Main View

struct EventsView: View {
    @EnvironmentObject private var tournaments: TournamentsStore
    @EnvironmentObject private var groupsStore: GroupsStore

    @State private var searchText: String = ""
    @State private var selectedScope: Scope = .all
    @State private var sort: Sort = .distance
    @State private var events: [Event] = Event.sample

    @State private var showLauncher = false
    @State private var showMessages = false

    // Filters
    @State private var filter: EventsFilter = .default
    @State private var showFilters: Bool = false

    // New: browse mode toggle (default to Groups so it's on the left)
    @State private var mode: BrowseMode = .groups

    // New: groups row actions (chips removed to match tournaments header)
    private enum SkillLevel: String, CaseIterable, Identifiable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
        var id: String { rawValue }
    }
    @State private var selectedGroupSkill: SkillLevel? = nil

    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Segmented control (Groups on left, Tournaments on right)
                    Picker("Browse", selection: $mode) {
                        Text(BrowseMode.groups.rawValue).tag(BrowseMode.groups)
                        Text(BrowseMode.tournaments.rawValue).tag(BrowseMode.tournaments)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.top, 8)

                    // Search under toggle
                    if mode == .tournaments {
                        searchHeader
                            .padding(.horizontal)
                    } else {
                        searchHeaderGroups
                            .padding(.horizontal)
                    }

                    // Match header layout for both modes: Sort + Filters only
                    headerSortFiltersRow

                    if mode == .tournaments {
                        LazyVStack(spacing: 12, pinnedViews: []) {
                            ForEach(filteredAndSorted) { event in
                                NavigationLink {
                                    EventDetailsView(event: event)
                                } label: {
                                    ZStack(alignment: .topTrailing) {
                                        EventCard(event: event)

                                        if tournaments.isJoined(id: event.id) {
                                            Button {
                                                tournaments.leave(id: event.id)
                                            } label: {
                                                Text("Leave")
                                                    .font(.caption.bold())
                                            }
                                            .buttonStyle(.bordered)
                                            .tint(.red)
                                            .padding(8)
                                        } else {
                                            Button {
                                                tournaments.join(event)
                                            } label: {
                                                Text("Join")
                                                    .font(.caption.bold())
                                            }
                                            .buttonStyle(.borderedProminent)
                                            .padding(8)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.bottom, 24)
                    } else {
                        // Groups mode list (content unchanged)
                        LazyVStack(spacing: 12) {
                            ForEach(filteredGroupPlay) { item in
                                let evt = eventFromGroupItem(item)
                                NavigationLink {
                                    EventDetailsView(event: evt)
                                } label: {
                                    ZStack(alignment: .topTrailing) {
                                        EventCard(event: evt)

                                        if groupsStore.isJoined(groupName: item.groupName) {
                                            Button {
                                                groupsStore.leave(groupName: item.groupName)
                                            } label: {
                                                Text("Leave")
                                                    .font(.caption.bold())
                                            }
                                            .buttonStyle(.bordered)
                                            .tint(.red)
                                            .padding(8)
                                        } else {
                                            Button {
                                                groupsStore.join(groupName: item.groupName, color: .teal)
                                            } label: {
                                                Text("Join")
                                                    .font(.caption.bold())
                                            }
                                            .buttonStyle(.borderedProminent)
                                            .padding(8)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                                .buttonStyle(.plain)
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
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("OneDink")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("OneDink")
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showLauncher = true
                    } label: {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .accessibilityLabel("Explore Pages")
                }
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
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(mode == .tournaments ? "Nearby Events" : "Upcoming Group Play")
            .fullScreenCover(isPresented: $showFilters) {
                EventsFilterSheet(filter: $filter)
            }
            .fullScreenCover(isPresented: $showLauncher) {
                AllPagesLauncher(isPresented: $showLauncher)
            }
            .navigationDestination(isPresented: $showMessages) {
                MessagesView()
            }
        }
    }

    // MARK: - Common header row (Sort + Filters)

    private var headerSortFiltersRow: some View {
        HStack {
            Menu {
                Picker("Sort", selection: $sort) {
                    ForEach(Sort.allCases, id: \.self) { s in
                        Text(s.title).tag(s)
                    }
                }
            } label: {
                Label("Sort: \(sort.title)", systemImage: "arrow.up.arrow.down")
                    .font(.subheadline)
            }

            Spacer()

            Button {
                showFilters = true
            } label: {
                Label("Filters", systemImage: "line.3.horizontal.decrease.circle")
                    .font(.subheadline)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
        .padding(.top, 4)
    }

    // MARK: - Header sections

    private var searchHeader: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("Search events", text: $searchText)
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

    // Separate search for groups mode
    @State private var searchGroups: String = ""

    private var searchHeaderGroups: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("Search group play", text: $searchGroups)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
            if !searchGroups.isEmpty {
                Button {
                    searchGroups = ""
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

    // MARK: - Data helpers (Tournaments)

    private var filteredAndSorted: [Event] {
        var list = events

        // Search
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.title.lowercased().contains(q) ||
                $0.location.lowercased().contains(q) ||
                $0.dateString.lowercased().contains(q)
            }
        }

        // Filters
        if filter.surface != .any {
            list = list.filter { $0.surface == filter.surface }
        }
        if filter.minAttendees > 0 {
            list = list.filter { $0.attendees >= Int(filter.minAttendees) }
        }

        // Cost tri-state
        switch filter.cost {
            case .any:
                break
            case .freeOnly:
                list = list.filter { $0.isFree }
            case .paidOnly:
                list = list.filter { !$0.isFree }
        }

        // Location contains
        let locQ = filter.locationQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !locQ.isEmpty {
            list = list.filter { $0.location.lowercased().contains(locQ) }
        }

        // Max distance
        if filter.useMaxDistance {
            list = list.filter { $0.distanceMiles <= filter.maxDistance }
        }

        // DUPR range
        list = list.filter { $0.dupr >= filter.duprMin && $0.dupr <= filter.duprMax }

        // Professional tournaments only
        if filter.proOnly {
            list = list.filter { $0.isProTournament }
        }

        // Prize money only
        if filter.prizeMoneyOnly {
            list = list.filter { $0.hasPrizeMoney }
        }

        // Sort
        switch sort {
        case .distance:
            list.sort { $0.distanceMiles < $1.distanceMiles }
        case .soonest:
            list.sort { $0.dateString < $1.dateString }
        case .popular:
            list.sort { $0.attendees > $1.attendees }
        }

        return list
    }

    // MARK: - Data helpers (Groups mode)

    private struct GroupPlayItem: Identifiable {
        let id = UUID()
        let groupName: String
        let title: String
        let date: Date
        let time: String
        let joinedCount: Int
        let capacity: Int
    }

    private var allGroupPlay: [GroupPlayItem] {
        // Synthesized upcoming group play items
        let base: [GroupPlayItem] = [
            GroupPlayItem(groupName: "Morning Dinkers", title: "Round Robin", date: Date().addingTimeInterval(3600 * 6), time: "6:00 PM", joinedCount: 6, capacity: 12),
            GroupPlayItem(groupName: "Weekend Warriors", title: "Ladder Night", date: Date().addingTimeInterval(3600 * 48), time: "10:00 AM", joinedCount: 10, capacity: 16),
            GroupPlayItem(groupName: "Beginners Club", title: "Beginner Clinic", date: Date().addingTimeInterval(3600 * 30), time: "9:30 AM", joinedCount: 8, capacity: 12),
            GroupPlayItem(groupName: "Doubles Strategy", title: "Doubles Scrimmage", date: Date().addingTimeInterval(3600 * 72), time: "7:30 PM", joinedCount: 12, capacity: 16),
            GroupPlayItem(groupName: "Advanced Play 4.0+", title: "Advanced Drills", date: Date().addingTimeInterval(3600 * 90), time: "7:00 PM", joinedCount: 10, capacity: 14)
        ]
        return base
    }

    private var filteredGroupPlay: [GroupPlayItem] {
        var list = allGroupPlay

        let q = searchGroups.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.groupName.lowercased().contains(q) ||
                $0.title.lowercased().contains(q) ||
                $0.time.lowercased().contains(q)
            }
        }

        // Sort by soonest date for a sensible default
        list.sort { $0.date < $1.date }
        return list
    }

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

struct EventCard: View {
    let event: Event
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(event.color.gradient)
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.white)
                )
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                Text(event.location)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                HStack(spacing: 8) {
                    Label(event.dateString, systemImage: "calendar")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("•")
                        .foregroundColor(.secondary)
                    Label(String(format: "%.1f mi", event.distanceMiles), systemImage: "location")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("•")
                        .foregroundColor(.secondary)
                    Label("\(event.attendees)", systemImage: "person.3")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                HStack(spacing: 8) {
                    Label(String(format: "DUPR %.1f", event.dupr), systemImage: "chart.bar")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    // Show mode as a small chip
                    Text(event.mode.rawValue)
                        .font(.caption2).bold()
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color(.systemGray6)))
                        .foregroundColor(.secondary)
                    if event.isProTournament {
                        Label("Pro", systemImage: "star.fill")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    if event.hasPrizeMoney {
                        Label("Prize $", systemImage: "dollarsign.circle.fill")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            Spacer()
            VStack(spacing: 6) {
                Text(event.surface.rawValue)
                    .font(.caption2).bold()
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color(.systemGray6)))
                if event.isFree {
                    Text("FREE")
                        .font(.caption2).bold()
                        .foregroundColor(.green)
                } else {
                    Text("PAID")
                        .font(.caption2).bold()
                        .foregroundColor(.orange)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
        )
    }
}

