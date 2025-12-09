import SwiftUI
import MapKit

struct CourtsMapSearchView: View {
    @State private var searchText: String = ""
    @State private var showFilters: Bool = false
    @State private var filters: CourtsFilter = .default

    @State private var showLauncher = false
    @State private var showMessages = false

    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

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

                if #available(iOS 17.0, *) {
                    CourtsMapSearchView_iOS17()
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    CourtsMapSearchView_Legacy()
                        .ignoresSafeArea(edges: .bottom)
                }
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
        }
    }
}

// Minimal filter model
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

// Summary of active filters with a Clear button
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

// Sheet to edit filters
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

// Placeholder map content for iOS 17+ and legacy
@available(iOS 17.0, *)
struct CourtsMapSearchView_iOS17: View {
    var body: some View {
        Map(initialPosition: .region(.init(center: .init(latitude: 37.3349, longitude: -122.0090), span: .init(latitudeDelta: 0.2, longitudeDelta: 0.2))))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct CourtsMapSearchView_Legacy: View {
    var body: some View {
        Map(coordinateRegion: .constant(.init(center: .init(latitude: 37.3349, longitude: -122.0090), span: .init(latitudeDelta: 0.2, longitudeDelta: 0.2))))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
