import SwiftUI
import MapKit
import CoreLocation

struct CourtsMapSearchView: View {
    @State private var searchText: String = ""
    @State private var showFilters: Bool = false
    @State private var filters: CourtsFilter = .default

    @State private var showLauncher = false
    @State private var showMessages = false

    // Location manager
    @StateObject private var locationManager = CourtsLocationManager()

    // Use Long Island sample dataset
    @State private var allCourts: [Court] = Court.longIslandSample

    // Nearby radius in meters
    private let nearbyRadius: CLLocationDistance = 15_000 // ~15 km

    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    // Derived: filtered by search and facet filters first
    private var filteredCourts: [Court] {
        var list = allCourts

        // Apply filters
        if filters.indoorOnly {
            list = list.filter { $0.indoor }
        }
        if filters.hasLights {
            list = list.filter { $0.lights }
        }
        if filters.openNow {
            list = list.filter { $0.openNow }
        }
        if filters.minRating > 0 {
            list = list.filter { $0.rating >= Int(filters.minRating) }
        }

        // Search
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.name.lowercased().contains(q) ||
                $0.address.lowercased().contains(q)
            }
        }

        return list
    }

    // Derived: nearby relative to user location
    private var nearbyCourts: [Court] {
        guard let userLoc = locationManager.location else {
            return filteredCourts // if we don't have location yet, show all filtered
        }
        return filteredCourts
            .map { court in
                var c = court
                c.distance = userLoc.distance(from: CLLocation(latitude: c.coordinate.latitude, longitude: c.coordinate.longitude))
                return c
            }
            .filter { $0.distance ?? .greatestFiniteMagnitude <= nearbyRadius }
            .sorted { ($0.distance ?? .greatestFiniteMagnitude) < ($1.distance ?? .greatestFiniteMagnitude) }
    }

    // Long Island default region (center roughly near Nassau/Suffolk)
    private var longIslandRegion: MKCoordinateRegion {
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 40.789, longitude: -73.135),
            span: MKCoordinateSpan(latitudeDelta: 0.6, longitudeDelta: 0.8)
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                // Search + Filters Row
                HStack(spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search courts", text: $searchText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))

                    Button {
                        showFilters = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                            Text("Filters")
                        }
                        .font(.subheadline).bold()
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6))
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Filters")
                }
                .padding(.horizontal)

                if filters.hasAnyActive {
                    FiltersSummaryView(filters: filters) {
                        filters = .default
                    }
                    .padding(.horizontal)
                }

                // Split layout: Map (top half), List (bottom half)
                GeometryReader { geo in
                    VStack(spacing: 0) {
                        // Top: Map (50% height)
                        Group {
                            if #available(iOS 17.0, *) {
                                CourtsMap_iOS17(
                                    userLocation: locationManager.location,
                                    courts: (nearbyCourts.isEmpty ? filteredCourts : nearbyCourts),
                                    initialFallbackRegion: longIslandRegion
                                )
                            } else {
                                CourtsMap_Legacy(
                                    userRegion: regionForLegacy(userLocation: locationManager.location) ?? longIslandRegion,
                                    courts: (nearbyCourts.isEmpty ? filteredCourts : nearbyCourts)
                                )
                            }
                        }
                        .frame(height: geo.size.height * 0.5)
                        .clipped()

                        Divider()

                        // Bottom: List of courts (50% height)
                        courtsListView
                            .frame(height: geo.size.height * 0.5)
                    }
                    .ignoresSafeArea(edges: .bottom)
                }

                // Removed previous horizontal scroller; list replaces it
            }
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
            .navigationTitle("Courts")
            .sheet(isPresented: $showFilters) {
                CourtsFilterSheet(filters: $filters)
                    .presentationDetents([.medium, .large])
            }
            .fullScreenCover(isPresented: $showLauncher) {
                AllPagesLauncher(isPresented: $showLauncher)
            }
            .navigationDestination(isPresented: $showMessages) {
                MessagesView()
            }
            .onAppear {
                // Kick off location permissions if not determined
                if locationManager.authorization == .notDetermined {
                    locationManager.requestAuthorization()
                }
            }
        }
    }

    // Bottom list content
    private var courtsListView: some View {
        let list = nearbyCourts.isEmpty ? filteredCourtsWithComputedDistanceIfUserUnknown() : nearbyCourts
        return List {
            if list.isEmpty {
                if locationManager.authorization == .authorizedAlways || locationManager.authorization == .authorizedWhenInUse {
                    Text("No nearby courts within 15 km.")
                        .foregroundColor(.secondary)
                } else {
                    Button {
                        locationManager.requestAuthorization()
                    } label: {
                        Label("Enable Location to See Nearby Courts", systemImage: "location")
                            .font(.subheadline.bold())
                    }
                    .buttonStyle(.plain)
                }
            } else {
                ForEach(list) { court in
                    HStack(alignment: .top, spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(Color.green.opacity(0.18))
                                .frame(width: 36, height: 36)
                            Image(systemName: "sportscourt.fill")
                                .foregroundColor(.green)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(court.name)
                                .font(.subheadline).bold()
                                .lineLimit(1)
                            Text(court.address)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)

                            HStack(spacing: 6) {
                                if let d = court.distance {
                                    Text(distanceString(d))
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                if court.indoor {
                                    Text("Indoor")
                                        .font(.caption2).bold()
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(Capsule().fill(Color(.systemGray6)))
                                }
                                if court.lights {
                                    Image(systemName: "lightbulb.fill")
                                        .font(.caption2)
                                        .foregroundColor(.yellow)
                                }
                                if court.openNow {
                                    Text("Open")
                                        .font(.caption2).bold()
                                        .foregroundColor(.green)
                                }
                                if court.rating > 0 {
                                    Text("⭐️ \(court.rating)")
                                        .font(.caption2)
                                }
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                }
            }
        }
        .listStyle(.plain)
    }

    // If we don't have a user location, compute an approximate distance from the LI center
    private func filteredCourtsWithComputedDistanceIfUserUnknown() -> [Court] {
        var list = filteredCourts
        let fallbackOrigin = CLLocation(latitude: longIslandRegion.center.latitude, longitude: longIslandRegion.center.longitude)
        list = list.map { c in
            var m = c
            m.distance = fallbackOrigin.distance(from: CLLocation(latitude: c.coordinate.latitude, longitude: c.coordinate.longitude))
            return m
        }
        return list.sorted { ($0.distance ?? .greatestFiniteMagnitude) < ($1.distance ?? .greatestFiniteMagnitude) }
    }

    private func regionForLegacy(userLocation: CLLocation?) -> MKCoordinateRegion? {
        if let loc = userLocation {
            return MKCoordinateRegion(
                center: loc.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.15, longitudeDelta: 0.15)
            )
        } else {
            return nil
        }
    }

    private func distanceString(_ meters: CLLocationDistance) -> String {
        let miles = meters / 1609.34
        if miles < 1 {
            return String(format: "%.0f m", meters)
        } else {
            return String(format: "%.1f mi", miles)
        }
    }
}

// MARK: - Filter model (unchanged)

struct CourtsFilter: Equatable {
    var indoorOnly: Bool = false
    var hasLights: Bool = false
    var openNow: Bool = false
    var minRating: Double = 0

    static var `default`: CourtsFilter { CourtsFilter() }

    var hasAnyActive: Bool {
        indoorOnly || hasLights || openNow || minRating > 0
    }
}

// Summary of active filters with a Clear button (unchanged)
struct FiltersSummaryView: View {
    let filters: CourtsFilter
    var onClear: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            if filters.indoorOnly { Chip("Indoor") }
            if filters.hasLights { Chip("Lights") }
            if filters.openNow { Chip("Open Now") }
            if filters.minRating > 0 { Chip("⭐️ \(Int(filters.minRating))+") }

            Spacer()
            Button("Clear") { onClear() }
                .font(.caption).bold()
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6))
        )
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

// Sheet to edit filters (unchanged)
struct CourtsFilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var filters: CourtsFilter

    var body: some View {
        NavigationStack {
            Form {
                Section("Basics") {
                    Toggle("Indoor only", isOn: $filters.indoorOnly)
                    Toggle("Has lights", isOn: $filters.hasLights)
                    Toggle("Open now", isOn: $filters.openNow)
                }
                Section("Rating") {
                    HStack {
                        Text("Min rating")
                        Spacer()
                        Text("\(Int(filters.minRating))")
                            .foregroundColor(.secondary)
                    }
                    Slider(value: $filters.minRating, in: 0...5, step: 1)
                }
            }
            .navigationTitle("Filters")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Models and Location Manager

struct Court: Identifiable, Equatable {
    static func == (lhs: Court, rhs: Court) -> Bool {
        lhs.id == rhs.id
    }
    
    let id = UUID()
    var name: String
    var address: String
    var coordinate: CLLocationCoordinate2D
    var indoor: Bool
    var lights: Bool
    var openNow: Bool
    var rating: Int

    // runtime-only
    var distance: CLLocationDistance? = nil

    // Long Island sample courts
    static let longIslandSample: [Court] = [
        .init(name: "Eisenhower Park Courts",
              address: "Eisenhower Park, East Meadow, NY",
              coordinate: .init(latitude: 40.7238, longitude: -73.5724),
              indoor: false, lights: true, openNow: true, rating: 5),
        .init(name: "Bethpage Community Park",
              address: "1001 Stewart Ave, Bethpage, NY",
              coordinate: .init(latitude: 40.7406, longitude: -73.4821),
              indoor: false, lights: true, openNow: true, rating: 4),
        .init(name: "Cedar Creek Park",
              address: "3340 Merrick Rd, Seaford, NY",
              coordinate: .init(latitude: 40.6550, longitude: -73.4865),
              indoor: false, lights: true, openNow: true, rating: 4),
        .init(name: "Kings Park Pickleball",
              address: "Kings Park, NY",
              coordinate: .init(latitude: 40.8893, longitude: -73.2576),
              indoor: false, lights: false, openNow: true, rating: 3),
        .init(name: "Wantagh Park Courts",
              address: "1 King Rd, Wantagh, NY",
              coordinate: .init(latitude: 40.6662, longitude: -73.5097),
              indoor: false, lights: true, openNow: false, rating: 4),
        .init(name: "Cantiague Park",
              address: "480 W John St, Hicksville, NY",
              coordinate: .init(latitude: 40.7602, longitude: -73.5394),
              indoor: false, lights: true, openNow: true, rating: 5),
        .init(name: "Christopher Morley Park",
              address: "500 Searingtown Rd, Roslyn, NY",
              coordinate: .init(latitude: 40.7809, longitude: -73.6610),
              indoor: false, lights: false, openNow: true, rating: 4),
        .init(name: "Baldwin Park Courts",
              address: "3232 Grand Ave, Baldwin, NY",
              coordinate: .init(latitude: 40.6381, longitude: -73.6066),
              indoor: false, lights: true, openNow: false, rating: 3),
        .init(name: "Holtsville Ecology Site",
              address: "249 Buckley Rd, Holtsville, NY",
              coordinate: .init(latitude: 40.8127, longitude: -73.0409),
              indoor: false, lights: false, openNow: true, rating: 4),
        .init(name: "Harbor Links",
              address: "1 Fairway Dr, Port Washington, NY",
              coordinate: .init(latitude: 40.8347, longitude: -73.6753),
              indoor: true, lights: true, openNow: true, rating: 5)
    ]
}

@MainActor
final class CourtsLocationManager: NSObject, ObservableObject, @MainActor CLLocationManagerDelegate {
    @Published var authorization: CLAuthorizationStatus = .notDetermined
    @Published var location: CLLocation? = nil

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestAuthorization() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        if authorization == .authorizedWhenInUse || authorization == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let last = locations.last {
            // Already on the main actor due to @MainActor on the class.
            self.location = last
        }
    }
}

// MARK: - Map Views

@available(iOS 17.0, *)
private struct CourtsMap_iOS17: View {
    let userLocation: CLLocation?
    let courts: [Court]
    var initialFallbackRegion: MKCoordinateRegion

    @State private var position: MapCameraPosition = .automatic
    @State private var hasCentered = false

    // Equatable proxy for user coordinate
    private struct LatLonKey: Equatable {
        let lat: Double
        let lon: Double
    }

    private var userLatLonKey: LatLonKey? {
        guard let c = userLocation?.coordinate else { return nil }
        return LatLonKey(lat: c.latitude, lon: c.longitude)
    }

    var body: some View {
        Map(position: $position) {
            if let _ = userLocation {
                UserAnnotation()
            }
            ForEach(courts) { court in
                Annotation(court.name, coordinate: court.coordinate) {
                    VStack(spacing: 4) {
                        Image(systemName: "sportscourt.fill")
                            .foregroundColor(.green)
                            .padding(6)
                            .background(Circle().fill(.thinMaterial))
                        Text(court.name)
                            .font(.caption2)
                            .padding(4)
                            .background(RoundedRectangle(cornerRadius: 6).fill(.ultraThinMaterial))
                    }
                }
            }
        }
        .mapStyle(.standard)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // Center on Long Island initially
            if !hasCentered {
                position = .region(initialFallbackRegion)
                hasCentered = true
            }
        }
        // If user location appears later, center once on it (first time only)
        .onChange(of: userLatLonKey) { _, newKey in
            guard let key = newKey else { return }
            if hasCentered == true {
                return
            }
            let coord = CLLocationCoordinate2D(latitude: key.lat, longitude: key.lon)
            position = .region(
                MKCoordinateRegion(
                    center: coord,
                    span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12)
                )
            )
            hasCentered = true
        }
    }
}

private struct CourtsMap_Legacy: View {
    @State var userRegion: MKCoordinateRegion
    let courts: [Court]

    var body: some View {
        Map(coordinateRegion: $userRegion, annotationItems: courts) { court in
            MapAnnotation(coordinate: court.coordinate) {
                VStack(spacing: 4) {
                    Image(systemName: "sportscourt.fill")
                        .foregroundColor(.green)
                        .padding(6)
                        .background(Circle().fill(Color(.systemBackground)))
                        .shadow(radius: 2)
                    Text(court.name)
                        .font(.caption2)
                        .padding(4)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Color(.systemBackground)))
                        .shadow(radius: 1)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
