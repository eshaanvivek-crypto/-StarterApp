import SwiftUI

private enum CruisePalette {
    static let ink = Color(red: 0.06, green: 0.15, blue: 0.27)
    static let navy = Color(red: 0.05, green: 0.20, blue: 0.32)
    static let ocean = Color(red: 0.08, green: 0.43, blue: 0.52)
    static let gold = Color(red: 0.94, green: 0.71, blue: 0.34)
    static let canvas = Color(red: 0.96, green: 0.97, blue: 0.96)
    static let muted = Color(red: 0.40, green: 0.47, blue: 0.52)
}

private enum CruiseTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case itinerary = "Itinerary"
    case ship = "The ship"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .itinerary: "map.fill"
        case .ship: "ferry.fill"
        }
    }
}

private enum CruiseSheet: String, Identifiable {
    case packing
    case help
    case about

    var id: String { rawValue }
}

struct CruiseExperienceView: View {
    @State private var selectedTab: CruiseTab = .home
    @State private var activeSheet: CruiseSheet?

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .home:
                    homePage
                case .itinerary:
                    itineraryPage
                case .ship:
                    shipPage
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            tabBar
        }
        .background(CruisePalette.canvas.ignoresSafeArea())
        .preferredColorScheme(.light)
        .sheet(item: $activeSheet) { sheet in
            CruiseInfoSheet(sheet: sheet)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var homePage: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                pageHeader(eyebrow: "YOUR CRUISE COMPANION", title: "Welcome aboard")

                shipFeatureCard

                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                    Text("Independent fan-made concept · Not affiliated with Carnival")
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(CruisePalette.muted)
                .frame(maxWidth: .infinity, alignment: .leading)

                sectionHeading("Make it your voyage", subtitle: "A few handy places to start")

                VStack(spacing: 12) {
                    actionRow(
                        symbol: "map",
                        tint: CruisePalette.ocean,
                        title: "Browse a sample itinerary",
                        detail: "A planning example, not a live schedule"
                    ) {
                        selectedTab = .itinerary
                    }
                    actionRow(
                        symbol: "checklist",
                        tint: Color(red: 0.67, green: 0.39, blue: 0.20),
                        title: "Build your packing list",
                        detail: "Keep your cruise-day essentials together"
                    ) {
                        activeSheet = .packing
                    }
                }

                Text("Always confirm sailing dates, port calls and onboard details with your booking and Carnival Cruise Line.")
                    .font(.system(size: 12))
                    .foregroundStyle(CruisePalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
        }
    }

    private var shipFeatureCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [CruisePalette.navy, CruisePalette.ocean],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(.white.opacity(0.06))
                .frame(width: 210, height: 210)
                .offset(x: 230, y: -82)
            Circle()
                .stroke(.white.opacity(0.13), lineWidth: 1)
                .frame(width: 240, height: 240)
                .offset(x: 215, y: 120)

            Image(systemName: "ferry.fill")
                .font(.system(size: 112, weight: .regular))
                .foregroundStyle(CruisePalette.gold.opacity(0.88))
                .rotationEffect(.degrees(-5))
                .offset(x: 220, y: 42)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Label("A VOYAGE OF YOUR OWN", systemImage: "sparkles")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(1.3)
                    .foregroundStyle(CruisePalette.gold)

                Text("CARNIVAL\nFIRENZE")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .tracking(0.7)
                    .lineSpacing(-2)
                    .foregroundStyle(.white)
                    .padding(.top, 14)

                Text("Italian-inspired days at sea")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.top, 7)

                Spacer(minLength: 18)

                Button {
                    selectedTab = .ship
                } label: {
                    HStack(spacing: 8) {
                        Text("Explore the ship")
                        Image(systemName: "arrow.right")
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(CruisePalette.ink)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(CruisePalette.gold, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(22)
            .frame(maxWidth: .infinity, minHeight: 270, alignment: .leading)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private var itineraryPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                pageHeader(eyebrow: "PLAN AHEAD", title: "Sample itinerary")

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(CruisePalette.ocean)
                    Text("An illustrative route for planning only. It is not a confirmed sailing or live port schedule.")
                        .font(.system(size: 13))
                        .foregroundStyle(CruisePalette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white, in: RoundedRectangle(cornerRadius: 16))

                VStack(spacing: 0) {
                    itineraryStop(
                        day: "01",
                        title: "Set sail from Long Beach",
                        detail: "Embarkation day · Check your documents and assigned arrival time",
                        symbol: "sun.max.fill",
                        isLast: false
                    )
                    itineraryStop(
                        day: "02",
                        title: "At sea",
                        detail: "Settle in, find your favorite deck and enjoy a day onboard",
                        symbol: "water.waves",
                        isLast: false
                    )
                    itineraryStop(
                        day: "03",
                        title: "Port day",
                        detail: "Check your booking for the confirmed destination and all-aboard time",
                        symbol: "location.fill",
                        isLast: false
                    )
                    itineraryStop(
                        day: "04",
                        title: "Return to Long Beach",
                        detail: "Disembarkation · Follow the ship's onboard instructions",
                        symbol: "sailboat.fill",
                        isLast: true
                    )
                }

                Button {
                    activeSheet = .help
                } label: {
                    Label("What should I verify before sailing?", systemImage: "checkmark.shield")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(CruisePalette.navy)
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
        }
    }

    private var shipPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                pageHeader(eyebrow: "MEET YOUR SHIP", title: "Carnival Firenze")

                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [CruisePalette.navy, CruisePalette.ocean],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "water.waves")
                        .font(.system(size: 66, weight: .light))
                        .foregroundStyle(.white.opacity(0.13))
                        .offset(x: 93, y: 38)
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: "ferry.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(CruisePalette.gold)
                        Text("Bring a little Italian flair to sea.")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Use this independent guide to keep your own plans and essentials in one place.")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.8))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(22)
                }
                .frame(height: 205)

                sectionHeading("Ready when you are", subtitle: "Simple tools for cruise planning")
                VStack(spacing: 12) {
                    actionRow(
                        symbol: "checklist",
                        tint: Color(red: 0.67, green: 0.39, blue: 0.20),
                        title: "Packing checklist",
                        detail: "Start with the essentials"
                    ) {
                        activeSheet = .packing
                    }
                    actionRow(
                        symbol: "questionmark.circle",
                        tint: CruisePalette.ocean,
                        title: "Before you sail",
                        detail: "What to confirm with your cruise line"
                    ) {
                        activeSheet = .help
                    }
                    actionRow(
                        symbol: "info.circle",
                        tint: CruisePalette.ink,
                        title: "About this app",
                        detail: "Independent concept · No booking connection"
                    ) {
                        activeSheet = .about
                    }
                }
                Text("Ship features, venue names, opening times and services can change. Confirm current information through official Carnival channels.")
                    .font(.system(size: 12))
                    .foregroundStyle(CruisePalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(CruiseTab.allCases) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 18, weight: .semibold))
                        Text(tab.rawValue)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(selectedTab == tab ? CruisePalette.ocean : CruisePalette.muted)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selectedTab == tab ? .isSelected : [])
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.white)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(CruisePalette.ink.opacity(0.07))
                .frame(height: 1)
        }
    }

    private func pageHeader(eyebrow: String, title: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(eyebrow)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(1.5)
                .foregroundStyle(CruisePalette.ocean)
            Text(title)
                .font(.system(size: 27, weight: .bold, design: .rounded))
                .foregroundStyle(CruisePalette.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sectionHeading(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundStyle(CruisePalette.ink)
            Text(subtitle)
                .font(.system(size: 13))
                .foregroundStyle(CruisePalette.muted)
        }
    }

    private func actionRow(
        symbol: String,
        tint: Color,
        title: String,
        detail: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 44, height: 44)
                    .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(CruisePalette.ink)
                    Text(detail)
                        .font(.system(size: 11))
                        .foregroundStyle(CruisePalette.muted)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(CruisePalette.muted.opacity(0.7))
            }
            .padding(13)
            .background(.white, in: RoundedRectangle(cornerRadius: 18))
            .contentShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }

    private func itineraryStop(
        day: String,
        title: String,
        detail: String,
        symbol: String,
        isLast: Bool
    ) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(CruisePalette.ocean)
                    .frame(width: 36, height: 36)
                    .background(CruisePalette.ocean.opacity(0.10), in: Circle())
                if !isLast {
                    Rectangle()
                        .fill(CruisePalette.ocean.opacity(0.18))
                        .frame(width: 2, height: 60)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("DAY \(day)")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(1)
                    .foregroundStyle(CruisePalette.ocean)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(CruisePalette.ink)
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundStyle(CruisePalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 2)
            .padding(.bottom, 20)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .background(.white)
    }
}

private struct CruiseInfoSheet: View {
    let sheet: CruiseSheet
    @AppStorage("firenze.packing.checkedItems") private var savedItems = ""

    private let packingItems = [
        "Government-issued ID and travel documents",
        "Prescription medications",
        "Comfortable walking shoes",
        "Sun protection",
        "A small day bag for port visits"
    ]

    private var checkedItems: Set<String> {
        Set(savedItems.split(separator: "|").map(String.init))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch sheet {
                case .packing:
                    packingList
                case .help:
                    confirmationList
                case .about:
                    aboutContent
                }
            }
            .background(CruisePalette.canvas)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var title: String {
        switch sheet {
        case .packing: "Packing list"
        case .help: "Before you sail"
        case .about: "About this guide"
        }
    }

    private var packingList: some View {
        List {
            Section {
                ForEach(packingItems, id: \.self) { item in
                    Button {
                        toggle(item)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: checkedItems.contains(item) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(checkedItems.contains(item) ? CruisePalette.ocean : CruisePalette.muted)
                            Text(item)
                                .foregroundStyle(CruisePalette.ink)
                        }
                    }
                    .buttonStyle(.plain)
                }
            } footer: {
                Text("A personal reminder list, not an official packing policy. Check your booking for travel requirements.")
            }
        }
        .scrollContentBackground(.hidden)
    }

    private var confirmationList: some View {
        List {
            Section("Confirm with your booking") {
                Label("Sailing date, terminal and arrival window", systemImage: "calendar")
                Label("Ports, excursions and all-aboard times", systemImage: "map")
                Label("Travel documents and entry requirements", systemImage: "doc.text")
                Label("Current onboard services and venue hours", systemImage: "clock")
            }
            Section {
                Text("This companion is informational only. Official cruise documents and Carnival Cruise Line are the source of truth.")
                    .font(.footnote)
                    .foregroundStyle(CruisePalette.muted)
            }
        }
        .scrollContentBackground(.hidden)
    }

    private var aboutContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: "sailboat.fill")
                .font(.system(size: 34))
                .foregroundStyle(CruisePalette.ocean)
            Text("An independent cruise-planning concept")
                .font(.title3.bold())
                .foregroundStyle(CruisePalette.ink)
            Text("This app is not an official Carnival Cruise Line product, does not access bookings, and does not provide live sailing information. The sample itinerary is illustrative; verify all details with your cruise line.")
                .font(.body)
                .foregroundStyle(CruisePalette.muted)
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func toggle(_ item: String) {
        var updated = checkedItems
        if updated.contains(item) {
            updated.remove(item)
        } else {
            updated.insert(item)
        }
        savedItems = updated.sorted().joined(separator: "|")
    }
}
