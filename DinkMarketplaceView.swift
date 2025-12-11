import SwiftUI

enum Category: String, CaseIterable, Identifiable, Codable {
    case paddles = "Paddles"
    case balls = "Balls"
    case shoes = "Shoes"
    case apparel = "Apparel"
    case accessories = "Accessories"
    var id: String { rawValue }
}

enum Condition: String, CaseIterable, Identifiable, Codable {
    case newWithTags = "New with tags"
    case newWithoutTags = "New without tags"
    case likeNew = "Like new"
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"
    var id: String { rawValue }
}

struct Item: Identifiable, Equatable {
    let id = UUID()
    var title: String
    var price: Double
    var category: Category
    var color: Color // primary card color (legacy placeholder)
    // Poshmark-like fields
    var brand: String
    var sizes: [String]
    var colorName: String
    var condition: Condition
    var createdAt: Date
    var liked: Bool
    var saved: Bool
    var images: [Color] // placeholder for image carousel

    static let sample: [Item] = [
        .init(title: "Pro Paddle X", price: 179, category: .paddles, color: .purple,
              brand: "Selkirk", sizes: ["Std"], colorName: "Purple", condition: .likeNew,
              createdAt: Date().addingTimeInterval(-60*60*2), liked: false, saved: false,
              images: [.purple, .indigo, .pink]),
        .init(title: "Tournament Balls (12)", price: 24, category: .balls, color: .yellow,
              brand: "Franklin", sizes: ["12-pack"], colorName: "Yellow", condition: .newWithTags,
              createdAt: Date().addingTimeInterval(-60*60*26), liked: false, saved: false,
              images: [.yellow, .orange]),
        .init(title: "Court Shoes", price: 129, category: .shoes, color: .blue,
              brand: "Nike", sizes: ["M 10", "M 10.5"], colorName: "Blue", condition: .good,
              createdAt: Date().addingTimeInterval(-60*60*6), liked: true, saved: false,
              images: [.blue, .teal]),
        .init(title: "Performance Tee", price: 39, category: .apparel, color: .green,
              brand: "Lululemon", sizes: ["M", "L"], colorName: "Green", condition: .likeNew,
              createdAt: Date().addingTimeInterval(-60*60*72), liked: false, saved: true,
              images: [.green, .mint]),
        .init(title: "Grip Tape", price: 9, category: .accessories, color: .orange,
              brand: "Tourna", sizes: ["Std"], colorName: "Orange", condition: .newWithoutTags,
              createdAt: Date().addingTimeInterval(-60*20), liked: false, saved: false,
              images: [.orange, .red, .yellow])
    ]
}

enum MarketplaceSort: String, CaseIterable {
    case recommended = "Recommended"
    case justIn = "Just In"
    case priceLowHigh = "Price: Low to High"
    case priceHighLow = "Price: High to Low"
    var title: String { rawValue }
}

private let gridColumns: [GridItem] = [
    GridItem(.flexible(), spacing: 12),
    GridItem(.flexible(), spacing: 12)
]

// MARK: - Category chips

struct CategoryChips: View {
    let categories: [Category]
    @Binding var selected: Category?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    selected = nil
                } label: {
                    Text("All")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(selected == nil ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
                        )
                        .overlay(
                            Capsule().stroke(selected == nil ? Color.accentColor : Color(.systemGray4), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)

                ForEach(categories) { cat in
                    let isOn = selected == cat
                    Button {
                        selected = cat
                    } label: {
                        Text(cat.rawValue)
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
        }
    }
}

// MARK: - Item Card (with like/save/share)

struct ItemCard: View {
    @Binding var item: Item
    var onShare: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(item.color.gradient)
                    .frame(height: 140)
                    .overlay(
                        Image(systemName: "bag.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(.white)
                    )

                HStack(spacing: 6) {
                    Button {
                        item.saved.toggle()
                    } label: {
                        Image(systemName: "bookmark.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .padding(8)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)

                    Button {
                        item.liked.toggle()
                    } label: {
                        Image(systemName: item.liked ? "heart.fill" : "heart")
                            .foregroundColor(item.liked ? .red : .primary)
                            .font(.system(size: 16, weight: .semibold))
                            .padding(8)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)

                    Button {
                        onShare()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .padding(8)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(8)
            }

            Text(item.title)
                .font(.subheadline).bold()
                .lineLimit(2)

            HStack(spacing: 6) {
                Text(String(format: "$%.0f", item.price))
                    .font(.headline)
                if item.condition == .newWithTags || item.condition == .newWithoutTags {
                    Text("NEW")
                        .font(.caption2).bold()
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.green.opacity(0.15)))
                }
                Spacer()
                Text(item.brand)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14).fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
        )
    }
}

// MARK: - Filters

struct MarketplaceFilters: Equatable {
    var selectedBrands: Set<String> = []
    var selectedSizes: Set<String> = []
    var selectedColors: Set<String> = []
    var selectedConditions: Set<Condition> = []
    var minPrice: Double? = nil
    var maxPrice: Double? = nil
    var selectedCategory: Category? = nil

    static var `default`: MarketplaceFilters { MarketplaceFilters() }

    var hasAnyActive: Bool {
        !selectedBrands.isEmpty ||
        !selectedSizes.isEmpty ||
        !selectedColors.isEmpty ||
        !selectedConditions.isEmpty ||
        minPrice != nil ||
        maxPrice != nil ||
        selectedCategory != nil
    }
}

// Codable wrapper to persist filters in @AppStorage
private struct MarketplaceFiltersCodable: Codable {
    var selectedBrands: [String]
    var selectedSizes: [String]
    var selectedColors: [String]
    var selectedConditions: [Condition]
    var minPrice: Double?
    var maxPrice: Double?
    var selectedCategory: Category?

    init(from filters: MarketplaceFilters) {
        self.selectedBrands = Array(filters.selectedBrands)
        self.selectedSizes = Array(filters.selectedSizes)
        self.selectedColors = Array(filters.selectedColors)
        self.selectedConditions = Array(filters.selectedConditions)
        self.minPrice = filters.minPrice
        self.maxPrice = filters.maxPrice
        self.selectedCategory = filters.selectedCategory
    }

    var asFilters: MarketplaceFilters {
        var f = MarketplaceFilters()
        f.selectedBrands = Set(selectedBrands)
        f.selectedSizes = Set(selectedSizes)
        f.selectedColors = Set(selectedColors)
        f.selectedConditions = Set(selectedConditions)
        f.minPrice = minPrice
        f.maxPrice = maxPrice
        f.selectedCategory = selectedCategory
        return f
    }
}

struct FiltersSheet: View {
    @Binding var filters: MarketplaceFilters
    let availableBrands: [String]
    let availableSizes: [String]
    let availableColors: [String]
    @Environment(\.dismiss) private var dismiss

    @State private var local: MarketplaceFilters = .default
    @State private var minPriceText: String = ""
    @State private var maxPriceText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    Picker("Category", selection: Binding(get: {
                        local.selectedCategory ?? .paddles
                    }, set: { newValue in
                        local.selectedCategory = newValue
                    })) {
                        Text("All").tag(Category?.none)
                        ForEach(Category.allCases) { cat in
                            Text(cat.rawValue).tag(Category?.some(cat))
                        }
                    }
                }

                Section("Brand") {
                    MultiSelectList(all: availableBrands, selected: $local.selectedBrands)
                }

                Section("Size") {
                    MultiSelectList(all: availableSizes, selected: $local.selectedSizes)
                }

                Section("Color") {
                    MultiSelectList(all: availableColors, selected: $local.selectedColors)
                }

                Section("Condition") {
                    MultiSelectConditions(selected: $local.selectedConditions)
                }

                Section("Price") {
                    HStack {
                        TextField("Min", text: $minPriceText)
                            .keyboardType(.numberPad)
                        Text("-")
                        TextField("Max", text: $maxPriceText)
                            .keyboardType(.numberPad)
                    }
                }

                if local.hasAnyActive {
                    Section {
                        Button("Clear All") {
                            local = .default
                            minPriceText = ""
                            maxPriceText = ""
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Filters")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        local.minPrice = Double(minPriceText)
                        local.maxPrice = Double(maxPriceText)
                        filters = local
                        dismiss()
                    }
                }
            }
            .onAppear {
                local = filters
                minPriceText = filters.minPrice.map { String(Int($0)) } ?? ""
                maxPriceText = filters.maxPrice.map { String(Int($0)) } ?? ""
            }
        }
    }
}

private struct MultiSelectList: View {
    let all: [String]
    @Binding var selected: Set<String>

    var body: some View {
        ForEach(all, id: \.self) { value in
            Button {
                toggle(value)
            } label: {
                HStack {
                    Text(value)
                    Spacer()
                    if selected.contains(value) {
                        Image(systemName: "checkmark").foregroundColor(.accentColor)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func toggle(_ value: String) {
        if selected.contains(value) {
            selected.remove(value)
        } else {
            selected.insert(value)
        }
    }
}

private struct MultiSelectConditions: View {
    @Binding var selected: Set<Condition>

    var body: some View {
        ForEach(Condition.allCases) { cond in
            Button {
                toggle(cond)
            } label: {
                HStack {
                    Text(cond.rawValue)
                    Spacer()
                    if selected.contains(cond) {
                        Image(systemName: "checkmark").foregroundColor(.accentColor)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func toggle(_ c: Condition) {
        if selected.contains(c) {
            selected.remove(c)
        } else {
            selected.insert(c)
        }
    }
}

// MARK: - Detail View

private struct ItemDetailView: View {
    @Binding var item: Item
    var onShare: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Carousel mock
                TabView {
                    ForEach(Array(item.images.enumerated()), id: \.offset) { _, color in
                        Rectangle()
                            .fill(color.gradient)
                            .frame(height: 320)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 48, weight: .light))
                                    .foregroundColor(.white.opacity(0.8))
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(.horizontal)
                    }
                }
                .frame(height: 340)
                .tabViewStyle(.page)
                .indexViewStyle(.page(backgroundDisplayMode: .interactive))

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(String(format: "$%.0f", item.price))
                            .font(.title2).bold()
                        Spacer()
                        Button {
                            item.liked.toggle()
                        } label: {
                            Image(systemName: item.liked ? "heart.fill" : "heart")
                                .foregroundColor(item.liked ? .red : .primary)
                        }
                        .buttonStyle(.plain)
                        Button(action: onShare) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .buttonStyle(.plain)
                    }
                    Text(item.title)
                        .font(.headline)

                    HStack(spacing: 8) {
                        InfoChip(item.brand)
                        InfoChip(item.condition.rawValue)
                        InfoChip(item.colorName)
                        if let size = item.sizes.first {
                            InfoChip(size)
                        }
                    }

                    Text("Seller")
                        .font(.subheadline).bold()
                        .padding(.top, 6)
                    HStack(spacing: 10) {
                        Circle().fill(item.color.gradient).frame(width: 36, height: 36)
                            .overlay(Image(systemName: "person").foregroundColor(.white))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("alexjohnson").bold().font(.subheadline)
                            Text("Top seller • Fast shipper").font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Button {
                            item.saved.toggle()
                        } label: {
                            Label(item.saved ? "Saved" : "Save", systemImage: item.saved ? "bookmark.fill" : "bookmark")
                        }
                        .buttonStyle(.bordered)
                    }

                    Text("Description")
                        .font(.subheadline).bold()
                        .padding(.top, 6)
                    Text("Gently used, great condition. Ships next day. Open to reasonable offers.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)

                // Actions
                HStack(spacing: 12) {
                    Button {
                        // Offer flow placeholder
                    } label: {
                        Text("Offer")
                            .font(.subheadline).bold()
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        // Buy flow placeholder
                    } label: {
                        Text("Buy Now")
                            .font(.subheadline).bold()
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal)
                .padding(.bottom, 12)
            }
        }
        .navigationTitle("Listing")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func InfoChip(_ text: String) -> some View {
        Text(text)
            .font(.caption).bold()
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color(.systemGray6)))
    }
}

// MARK: - Create Listing Sheet

private struct CreateListingSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var price: String = ""
    @State private var category: Category = .paddles
    @State private var brand: String = ""
    @State private var size: String = ""
    @State private var colorName: String = ""
    @State private var condition: Condition = .likeNew
    @State private var swatch: Color = .blue

    var onCreate: (Item) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Basics") {
                    TextField("Title", text: $title)
                    TextField("Price", text: $price)
                        .keyboardType(.decimalPad)
                    Picker("Category", selection: $category) {
                        ForEach(Category.allCases) { c in
                            Text(c.rawValue).tag(c)
                        }
                    }
                }
                Section("Details") {
                    TextField("Brand", text: $brand)
                    TextField("Size (e.g. M, 10, Std)", text: $size)
                    TextField("Color name", text: $colorName)
                    Picker("Condition", selection: $condition) {
                        ForEach(Condition.allCases) { c in
                            Text(c.rawValue).tag(c)
                        }
                    }
                    ColorPicker("Photo/Color Placeholder", selection: $swatch)
                }
            }
            .navigationTitle("Create Listing")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        let p = Double(price.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
                        let item = Item(
                            title: title.isEmpty ? "Untitled Listing" : title,
                            price: max(0, p),
                            category: category,
                            color: swatch,
                            brand: brand.isEmpty ? "Unknown" : brand,
                            sizes: size.isEmpty ? [] : [size],
                            colorName: colorName.isEmpty ? "Mixed" : colorName,
                            condition: condition,
                            createdAt: Date(),
                            liked: false,
                            saved: false,
                            images: [swatch, swatch.opacity(0.9), swatch.opacity(0.8)]
                        )
                        onCreate(item)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || price.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// MARK: - Seller Profile (new)

private struct SellerProfileView: View {
    // Navigation path binding to push settings
    @Binding var path: [DinkMarketplaceView.Route]

    // Placeholder seller metrics
    @State private var username: String = "alexjohnson"
    @State private var rating: Double = 4.9
    @State private var sales: Int = 128
    @State private var activeListings: Int = 6
    @State private var about: String = "Fast shipper • Verified seller • Pickle gear enthusiast"

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                HStack(spacing: 12) {
                    Circle()
                        .fill(LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 64, height: 64)
                        .overlay(
                            Text(String(username.prefix(1)).uppercased())
                                .font(.title2).bold()
                                .foregroundColor(.white)
                        )
                    VStack(alignment: .leading, spacing: 4) {
                        Text(username)
                            .font(.headline)
                        HStack(spacing: 10) {
                            Label(String(format: "%.1f", rating), systemImage: "star.fill")
                                .foregroundColor(.yellow)
                            Label("\(sales) sales", systemImage: "bag.fill")
                            Label("\(activeListings) active", systemImage: "doc.on.doc")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal)

                // About
                VStack(alignment: .leading, spacing: 8) {
                    Text("About")
                        .font(.headline)
                    Text(about)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                .padding(.horizontal)

                // Quick actions
                HStack(spacing: 12) {
                    Button {
                        // New listing flow (reuse CreateListingSheet in parent if desired)
                    } label: {
                        Label("Create Listing", systemImage: "plus.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        // Open payouts/settings
                    } label: {
                        Label("Payouts", systemImage: "creditcard.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal)

                // Tips
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tips")
                        .font(.headline)
                    Text("• Add clear photos and detailed descriptions.\n• Respond quickly to offers.\n• Ship within 2 days after sale.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                .padding(.horizontal)

                Spacer(minLength: 12)
            }
            .padding(.top, 12)
        }
        .navigationTitle("Seller Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    path.append(.marketSettings)
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 18, weight: .semibold))
                }
                .accessibilityLabel("Settings")
            }
        }
    }
}

// MARK: - Market Settings (placeholder)

private struct MarketSettingsView: View {
    var body: some View {
        List {
            Section("Selling") {
                Label("Payouts", systemImage: "creditcard")
                Label("Shipping", systemImage: "shippingbox.fill")
                Label("Return Policy", systemImage: "arrow.uturn.left.circle")
            }
            Section("Account") {
                Label("Profile", systemImage: "person.crop.circle")
                Label("Notifications", systemImage: "bell.badge")
                Label("Privacy", systemImage: "lock.shield")
            }
            Section("Support") {
                Label("Help Center", systemImage: "questionmark.circle")
                Label("Report an Issue", systemImage: "exclamationmark.bubble")
            }
        }
        .navigationTitle("Market Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Main View

struct DinkMarketplaceView: View {
    // Persisted recent searches and filters
    @AppStorage("market.recentSearches") private var recentSearchesData: String = "[]"
    @AppStorage("market.filters") private var filtersData: String = ""

    @State private var searchText: String = ""
    @State private var recentSearches: [String] = []
    @State private var selectedCategory: Category? = nil
    @State private var items: [Item] = Item.sample
    @State private var showFilters: Bool = false
    @State private var sort: MarketplaceSort = .recommended

    @State private var showLauncher = false
    @State private var showMessages = false

    @State private var filters: MarketplaceFilters = .default

    // Detail navigation
    @State private var selectedItemID: Item.ID? = nil

    // Share sheet
    @State private var shareItems: [Any] = []
    @State private var showShare: Bool = false

    // Sell
    @State private var showCreate: Bool = false

    // New: typed navigation for Saved and Liked lists and seller profile and settings
    enum Route: Hashable {
        case saved
        case liked
        case item(Item.ID)
        case sellerProfile
        case marketSettings
    }
    @State private var path: [Route] = []

    private let brandDarkGreen = Color(red: 0/255, green: 100/255, blue: 60/255)

    // Derived choices for filters
    private var allBrands: [String] {
        Array(Set(items.map { $0.brand })).sorted()
    }
    private var allSizes: [String] {
        Array(Set(items.flatMap { $0.sizes })).sorted()
    }
    private var allColors: [String] {
        Array(Set(items.map { $0.colorName })).sorted()
    }

    // Filtered + sorted (no savedOnly)
    private var filteredAndSortedItems: [Item] {
        var list = items

        // Category (from chips or filters)
        if let cat = selectedCategory ?? filters.selectedCategory {
            list = list.filter { $0.category == cat }
        }

        // Search
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.title.lowercased().contains(q) ||
                $0.brand.lowercased().contains(q) ||
                $0.colorName.lowercased().contains(q)
            }
        }

        // Faceted filters
        if !filters.selectedBrands.isEmpty {
            list = list.filter { filters.selectedBrands.contains($0.brand) }
        }
        if !filters.selectedSizes.isEmpty {
            list = list.filter { !$0.sizes.isDisjoint(with: filters.selectedSizes) }
        }
        if !filters.selectedColors.isEmpty {
            list = list.filter { filters.selectedColors.contains($0.colorName) }
        }
        if !filters.selectedConditions.isEmpty {
            list = list.filter { filters.selectedConditions.contains($0.condition) }
        }
        if let min = filters.minPrice {
            list = list.filter { $0.price >= min }
        }
        if let max = filters.maxPrice {
            list = list.filter { $0.price <= max }
        }

        // Sort
        switch sort {
        case .recommended:
            list.sort {
                if $0.saved != $1.saved { return $0.saved && !$1.saved }
                if $0.liked != $1.liked { return $0.liked && !$1.liked }
                return $0.createdAt > $1.createdAt
            }
        case .justIn:
            list.sort { $0.createdAt > $1.createdAt }
        case .priceLowHigh:
            list.sort { $0.price < $1.price }
        case .priceHighLow:
            list.sort { $0.price > $1.price }
        }

        return list
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 12) {
                    // Search + Filters (Add Listing moved to toolbar)
                    HStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)
                            TextField("Search marketplace", text: $searchText, onCommit: addRecentSearch)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                            if !searchText.isEmpty {
                                Button {
                                    addRecentSearch()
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

                        Button {
                            showFilters = true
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

                    // Recent searches (simple)
                    if !recentSearches.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(recentSearches, id: \.self) { term in
                                    Button {
                                        searchText = term
                                    } label: {
                                        Text(term)
                                            .font(.caption).bold()
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(Capsule().fill(Color(.systemGray6)))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Category chips + Saved / Liked buttons
                    HStack(spacing: 8) {
                        CategoryChips(categories: Category.allCases, selected: $selectedCategory)

                        Button {
                            path.append(.saved)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "bookmark.fill")
                                Text("Saved")
                                    .font(.caption).bold()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Saved items")

                        Button {
                            path.append(.liked)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "heart.fill")
                                    .foregroundColor(.red)
                                Text("Liked")
                                    .font(.caption).bold()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Liked items")
                    }
                    .padding(.horizontal)

                    // Sort row
                    HStack {
                        Menu {
                            Picker("Sort", selection: $sort) {
                                ForEach(MarketplaceSort.allCases, id: \.self) { s in
                                    Text(s.title).tag(s)
                                }
                            }
                        } label: {
                            Label("Sort: \(sort.title)", systemImage: "arrow.up.arrow.down")
                                .font(.subheadline)
                        }

                        Spacer()

                        if filters.hasAnyActive {
                            Button {
                                filters = .default
                                persistFilters()
                            } label: {
                                Text("Clear Filters")
                                    .font(.subheadline)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 4)

                    // Grid
                    LazyVGrid(columns: gridColumns, spacing: 12) {
                        ForEach(filteredAndSortedItems) { item in
                            if let idx = items.firstIndex(of: item) {
                                NavigationLink(value: Route.item(item.id)) {
                                    ItemCard(item: $items[idx], onShare: {
                                        shareItems = [item.title, URL(string: "https://example.com/item/\(item.id.uuidString)")!]
                                        showShare = true
                                    })
                                }
                                .buttonStyle(.plain)
                            } else {
                                ItemCard(item: .constant(item), onShare: {})
                                    .disabled(true)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 16)
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("OneDink")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(brandDarkGreen)
                        .accessibilityLabel("OneDink")
                }
                // Left/top: Add Listing button (moved here)
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showCreate = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20, weight: .bold))
                    }
                    .accessibilityLabel("Add Listing")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        path.append(.sellerProfile)
                    } label: {
                        // Replace storefront icon with a user profile initial in a circle
                        ZStack {
                            Circle()
                                .fill(LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 28, height: 28)
                            Text(String("alexjohnson".prefix(1)).uppercased())
                                .font(.caption).bold()
                                .foregroundColor(.white)
                        }
                    }
                    .accessibilityLabel("Profile")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle("Marketplace")
            .sheet(isPresented: $showFilters) {
                FiltersSheet(filters: $filters,
                             availableBrands: allBrands,
                             availableSizes: allSizes,
                             availableColors: allColors)
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showCreate) {
                CreateListingSheet { newItem in
                    items.insert(newItem, at: 0)
                }
                .presentationDetents([.medium, .large])
            }
            .fullScreenCover(isPresented: $showLauncher) {
                AllPagesLauncher(isPresented: $showLauncher)
            }
            .navigationDestination(isPresented: $showMessages) {
                MessagesView()
            }
            // Typed destinations
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .saved:
                    SavedItemsView(items: $items) { id in
                        shareItems = [sharePayload(for: id).0, sharePayload(for: id).1]
                        showShare = true
                    }
                case .liked:
                    LikedItemsView(items: $items) { id in
                        shareItems = [sharePayload(for: id).0, sharePayload(for: id).1]
                        showShare = true
                    }
                case .item(let id):
                    if let idx = items.firstIndex(where: { $0.id == id }) {
                        ItemDetailView(item: $items[idx], onShare: {
                            let itm = items[idx]
                            shareItems = [itm.title, URL(string: "https://example.com/item/\(itm.id.uuidString)")!]
                            showShare = true
                        })
                    } else {
                        Text("Item not found")
                    }
                case .sellerProfile:
                    SellerProfileView(path: $path)
                case .marketSettings:
                    MarketSettingsView()
                }
            }
            .sheet(isPresented: $showShare) {
                ShareSheet(activityItems: shareItems)
            }
            .onAppear {
                loadRecentSearches()
                loadFilters()
            }
            .onChange(of: recentSearches) { _ in persistRecentSearches() }
            .onChange(of: filters) { _ in persistFilters() }
        }
    }

    // MARK: - Saved / Liked destinations

    private struct SavedItemsView: View {
        @Binding var items: [Item]
        var onShare: (Item.ID) -> Void

        var body: some View {
            List {
                let savedItems = items.enumerated().filter { $0.element.saved }
                if savedItems.isEmpty {
                    Text("No saved items yet.")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    ForEach(savedItems, id: \.element.id) { idx, _ in
                        ItemRow(index: idx, items: $items, onShare: onShare)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private struct LikedItemsView: View {
        @Binding var items: [Item]
        var onShare: (Item.ID) -> Void

        var body: some View {
            List {
                let likedItems = items.enumerated().filter { $0.element.liked }
                if likedItems.isEmpty {
                    Text("No liked items yet.")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    ForEach(likedItems, id: \.element.id) { idx, _ in
                        ItemRow(index: idx, items: $items, onShare: onShare)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Liked")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private struct ItemRow: View {
        let index: Int
        @Binding var items: [Item]
        var onShare: (Item.ID) -> Void

        var body: some View {
            let binding = Binding<Item>(
                get: { items[index] },
                set: { items[index] = $0 }
            )
            NavigationLink(value: Route.item(items[index].id)) {
                ItemCard(item: binding, onShare: {
                    onShare(items[index].id)
                })
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Persistence for recent searches

    private func loadRecentSearches() {
        if let data = recentSearchesData.data(using: .utf8),
           let arr = try? JSONDecoder().decode([String].self, from: data) {
            recentSearches = arr
        }
    }

    private func persistRecentSearches() {
        if let data = try? JSONEncoder().encode(recentSearches),
           let str = String(data: data, encoding: .utf8) {
            recentSearchesData = str
        }
    }

    private func addRecentSearch() {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if !recentSearches.contains(trimmed) {
            recentSearches.insert(trimmed, at: 0)
        }
        // limit to last 10
        if recentSearches.count > 10 {
            recentSearches.removeLast(recentSearches.count - 10)
        }
    }

    // MARK: - Persistence for filters

    private func loadFilters() {
        guard !filtersData.isEmpty,
              let data = filtersData.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(MarketplaceFiltersCodable.self, from: data) else {
            return
        }
        filters = decoded.asFilters
    }

    private func persistFilters() {
        let codable = MarketplaceFiltersCodable(from: filters)
        if let data = try? JSONEncoder().encode(codable),
           let str = String(data: data, encoding: .utf8) {
            filtersData = str
        }
    }

    // MARK: - Helpers

    private func sharePayload(for id: Item.ID) -> (String, URL) {
        let title = items.first(where: { $0.id == id })?.title ?? "Listing"
        let url = URL(string: "https://example.com/item/\(id.uuidString)")!
        return (title, url)
    }
}

private extension Array where Element == String {
    func isDisjoint(with set: Set<String>) -> Bool {
        return !self.contains { set.contains($0) }
    }
}

