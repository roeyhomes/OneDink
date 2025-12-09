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
                        headerHero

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

                        if filter.hasAnyActive {
                            FiltersSummaryRow(filter: filter) {
                                filter = .default
                            }
                            .padding(.horizontal)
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

    // Header hero section
    private var headerHero: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(LinearGradient(colors: [.green.opacity(0.6), .teal.opacity(0.6)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 56, height: 56)
                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Refine your search")
                    .font(.headline)
                Text("Find the right events by surface, level, cost, and more.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.black.opacity(0.05), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
        .padding(.horizontal, 0)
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

struct FiltersSummaryRow: View {
    let filter: EventsFilter
    var onClear: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            if filter.surface != .any { Chip(filter.surface.rawValue) }
            if filter.minAttendees > 0 { Chip("≥ \(Int(filter.minAttendees))") }

            // Replace switch with ifs to satisfy ViewBuilder
            if filter.cost == .freeOnly {
                Chip("Free")
            }
            if filter.cost == .paidOnly {
                Chip("Paid")
            }

            if !filter.locationQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Chip("Loc: \(filter.locationQuery)")
            }
            if filter.useMaxDistance {
                Chip("≤ \(Int(filter.maxDistance)) mi")
            }
            if filter.duprMin > 2.0 || filter.duprMax < 6.0 {
                Chip(String(format: "DUPR %.1f–%.1f", filter.duprMin, filter.duprMax))
            }
            if filter.proOnly { Chip("Pro") }
            if filter.prizeMoneyOnly { Chip("Prize $") }

            Spacer()
            Button("Clear") { onClear() }
                .font(.caption).bold()
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
    }

    @ViewBuilder
    private func Chip(_ text: String) -> some View {
        Text(text)
            .font(.caption).bold()
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color(.systemGray5)))
    }
}

// MARK: - Main View

struct EventsView: View {
    @State private var searchText: String = ""
    @State private var selectedScope: Scope = .all
    @State private var sort: Sort = .distance
    @State private var events: [Event] = Event.sample

    @State private var showLauncher = false
    @State private var showMessages = false

    // Filters
    @State private var filter: EventsFilter = .default
    @State private var showFilters: Bool = false

    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    searchHeader
                        .padding(.top, 8)

                    scopePicker
                        .padding(.horizontal)

                    // Sort + Filters row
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

                    if filter.hasAnyActive {
                        FiltersSummaryRow(filter: filter) {
                            filter = .default
                        }
                        .padding(.horizontal)
                    }

                    LazyVStack(spacing: 12, pinnedViews: []) {
                        ForEach(filteredAndSorted) { event in
                            EventCard(event: event)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 24)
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
                    Text("pickle")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("Pickle")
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
            .navigationTitle("Nearby Events")
            // Present filters as full-screen cover with the redesigned UI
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

    // MARK: - Header sections

    private var searchHeader: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search events", text: $searchText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
        }
        .padding(.horizontal)
    }

    private var scopePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Scope.allCases) { s in
                    let isOn = s == selectedScope
                    Button {
                        selectedScope = s
                    } label: {
                        Text(s.rawValue)
                            .font(.subheadline.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(isOn ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
                            )
                            .overlay(
                                Capsule().stroke(isOn ? Color.accentColor : Color(.systemGray4), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 4)
        }
    }

    // MARK: - Data helpers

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

        // Scope -> filter by play mode
        switch selectedScope {
        case .all:
            break
        case .mens:
            list = list.filter { $0.mode == .mens }
        case .womens:
            list = list.filter { $0.mode == .womens }
        case .mixed:
            list = list.filter { $0.mode == .mixed }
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
