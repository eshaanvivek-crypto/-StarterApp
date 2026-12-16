import Combine
import MapKit
import SwiftUI

struct WeatherDashboardView: View {
    @StateObject private var model = WeatherViewModel()
    @State private var showingLocationSearch = false
    @Namespace private var locationSwitcherNamespace
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        GeometryReader { geometry in
            let isLandscape = geometry.size.width > geometry.size.height
                && geometry.size.width >= 900
            let horizontalPadding: CGFloat = isLandscape ? 28 : 22
            let locationSwitcherWidth = max(
                0,
                geometry.size.width - horizontalPadding * 2 - 128
            )
            let locationSegmentWidth = max(
                112,
                min(
                    460,
                    locationSwitcherWidth / CGFloat(max(model.savedLocations.count, 1))
                )
            )

            ScrollView {
                VStack(alignment: .leading, spacing: isLandscape ? 16 : 24) {
                    header
                    savedLocations(segmentWidth: locationSegmentWidth)

                    if let conditions = model.conditions {
                        if isLandscape {
                            landscapeContent(conditions)
                        } else {
                            portraitContent(conditions)
                        }

                        if let notice = conditions.fallbackNotice {
                            Text(notice)
                                .font(.footnote)
                                .foregroundStyle(.white.opacity(0.82))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        attribution(conditions)
                    } else if model.isRefreshing {
                        ProgressView("Loading weather…")
                            .tint(.white)
                            .frame(maxWidth: .infinity, minHeight: 220)
                    } else {
                        unavailable
                    }

                    if let errorMessage = model.errorMessage, model.conditions != nil {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.82))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, horizontalPadding)
                .padding(.vertical, isLandscape ? 16 : 24)
                .frame(maxWidth: 1240)
                .frame(maxWidth: .infinity)
                .frame(minHeight: geometry.size.height, alignment: .top)
            }
            .scrollIndicators(.hidden)
            .background {
                WeatherBackdrop(kind: model.conditions?.current.kind)
                    .ignoresSafeArea()
            }
            .refreshable { await model.refresh() }
        }
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingLocationSearch) {
            LocationSearchView { location in
                showingLocationSearch = false
                Task { await model.select(location) }
            }
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await model.refresh()
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: 5 * 60 * 1_000_000_000)
                } catch {
                    return
                }
                await model.refresh()
            }
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 5) {
                Text(model.currentLocation.name.uppercased())
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.82))
                Text(model.currentLocation.subtitle)
                    .font(.title2.weight(.semibold))
                Text(model.updatedAt.map {
                    "Updated \($0.formatted(date: .omitted, time: .shortened))"
                } ?? "Weather for your location")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.74))
            }

            Spacer(minLength: 8)

            Button {
                showingLocationSearch = true
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.title3.weight(.semibold))
                    .frame(width: 46, height: 46)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .modifier(LiquidGlassControlSurface())
            .accessibilityLabel("Search for a location")

            Button {
                Task { await model.refresh() }
            } label: {
                Group {
                    if model.isRefreshing {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.title3.weight(.semibold))
                    }
                }
                .frame(width: 46, height: 46)
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .modifier(LiquidGlassControlSurface())
            .accessibilityLabel("Refresh weather")
            .disabled(model.isRefreshing)
        }
    }

    private func savedLocations(segmentWidth: CGFloat) -> some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(model.savedLocations) { location in
                        Button {
                            Task { await model.select(location) }
                        } label: {
                            ZStack {
                                if location.id == model.currentLocation.id {
                                    Capsule()
                                        .fill(.white.opacity(0.12))
                                        .matchedGeometryEffect(
                                            id: "selected-location",
                                            in: locationSwitcherNamespace
                                        )
                                        .modifier(LiquidGlassSwitcherSelection())
                                }

                                Text(location.name)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                    .frame(maxWidth: .infinity)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                            }
                            .frame(width: segmentWidth)
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(
                            location.id == model.currentLocation.id ? .isSelected : []
                        )
                    }
                }
            }
            .scrollIndicators(.hidden)
            .background(.white.opacity(0.09), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(.white.opacity(0.14), lineWidth: 1)
            }
            .clipShape(Capsule())
            .animation(
                .spring(response: 0.38, dampingFraction: 0.82),
                value: model.currentLocation.id
            )

            Button {
                showingLocationSearch = true
            } label: {
                Label("Add place", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .frame(height: 46)
            }
            .buttonStyle(.plain)
            .modifier(LiquidGlassControlSurface())
            .accessibilityLabel("Add a place")
        }
    }

    private func landscapeContent(_ conditions: WeatherConditions) -> some View {
        HStack(alignment: .top, spacing: 24) {
            VStack(alignment: .leading, spacing: 18) {
                currentWeather(conditions, compact: true)
                currentDetails(conditions)
            }
            .frame(minWidth: 320, maxWidth: 480, alignment: .topLeading)

            VStack(alignment: .leading, spacing: 18) {
                hourlyForecast(conditions)
                dailyForecast(conditions)
            }
            .frame(minWidth: 340, maxWidth: 560, alignment: .topLeading)
        }
        .frame(maxWidth: 1064, alignment: .center)
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func portraitContent(_ conditions: WeatherConditions) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            currentWeather(conditions)
            hourlyForecast(conditions)
            dailyForecast(conditions)
            currentDetails(conditions)
        }
    }

    @ViewBuilder
    private func currentWeather(
        _ conditions: WeatherConditions,
        compact: Bool = false
    ) -> some View {
        if compact {
            HStack(spacing: 18) {
                VStack(spacing: 2) {
                    Image(systemName: conditions.current.symbolName)
                        .symbolRenderingMode(.hierarchical)
                        .font(.system(size: 38, weight: .light))
                        .accessibilityHidden(true)

                    Text("\(Int(conditions.current.temperatureF.rounded()))°")
                        .font(.system(size: 76, weight: .thin, design: .rounded))
                        .minimumScaleFactor(0.65)
                        .lineLimit(1)
                        .accessibilityLabel(
                            "\(Int(conditions.current.temperatureF.rounded())) degrees Fahrenheit"
                        )
                }

                VStack(alignment: .leading, spacing: 9) {
                    Text(conditions.current.condition)
                        .font(.title3.weight(.medium))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)

                    Text("Feels like \(Int(conditions.current.feelsLikeF.rounded()))°")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.82))

                    if let today = conditions.daily.first {
                        HStack(spacing: 12) {
                            Label("H: \(Int(today.highF.rounded()))°", systemImage: "arrow.up")
                            Label("L: \(Int(today.lowF.rounded()))°", systemImage: "arrow.down")
                        }
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.84))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .background(.black.opacity(0.12), in: RoundedRectangle(cornerRadius: 24))
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: conditions.current.symbolName)
                    .symbolRenderingMode(.hierarchical)
                    .font(.system(size: 48, weight: .light))
                    .accessibilityHidden(true)

                Text("\(Int(conditions.current.temperatureF.rounded()))°")
                    .font(.system(size: 92, weight: .thin, design: .rounded))
                    .minimumScaleFactor(0.65)
                    .lineLimit(1)
                    .accessibilityLabel(
                        "\(Int(conditions.current.temperatureF.rounded())) degrees Fahrenheit"
                    )

                Text(conditions.current.condition)
                    .font(.title2.weight(.medium))

                Text("Feels like \(Int(conditions.current.feelsLikeF.rounded()))°")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.82))

                if let today = conditions.daily.first {
                    HStack(spacing: 14) {
                        Label("H: \(Int(today.highF.rounded()))°", systemImage: "arrow.up")
                        Label("L: \(Int(today.lowF.rounded()))°", systemImage: "arrow.down")
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.84))
                    .padding(.top, 2)
                }
            }
            .padding(.top, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(.black.opacity(0.12), in: RoundedRectangle(cornerRadius: 24))
        }
    }

    private func hourlyForecast(_ conditions: WeatherConditions) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Next 24 hours")
                    .font(.headline)
                Spacer()
                if let chance = conditions.current.precipitationChance {
                    Label("\(chance)% rain", systemImage: "drop.fill")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.8))
                }
            }

            if conditions.hourly.isEmpty {
                Text("Hourly forecast is temporarily unavailable.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            } else {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: 18) {
                        ForEach(conditions.hourly) { hour in
                            VStack(spacing: 11) {
                                Text(hour.label)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.white.opacity(0.8))
                                Image(systemName: hour.symbolName)
                                    .font(.title3)
                                    .symbolRenderingMode(.hierarchical)
                                    .accessibilityHidden(true)
                                Text("\(Int(hour.temperatureF.rounded()))°")
                                    .font(.body.weight(.semibold))
                                if let chance = hour.precipitationChance, chance > 0 {
                                    Label("\(chance)%", systemImage: "drop.fill")
                                        .font(.caption2)
                                        .foregroundStyle(.white.opacity(0.8))
                                } else {
                                    Text(" ")
                                        .font(.caption2)
                                }
                            }
                            .frame(width: 54)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)
            }
        }
        .weatherPanel()
    }

    private func dailyForecast(_ conditions: WeatherConditions) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("10-day forecast")
                .font(.headline)

            if conditions.daily.isEmpty {
                Text("Daily forecast is temporarily unavailable.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            } else {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: 18) {
                        ForEach(conditions.daily) { day in
                            VStack(spacing: 10) {
                                Text(day.label)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.white.opacity(0.8))
                                Image(systemName: day.symbolName)
                                    .font(.title3)
                                    .symbolRenderingMode(.hierarchical)
                                    .accessibilityHidden(true)
                                Text("\(Int(day.highF.rounded()))°")
                                    .font(.body.weight(.semibold))
                                Text("\(Int(day.lowF.rounded()))°")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.78))
                                if let chance = day.precipitationChance, chance > 0 {
                                    Label("\(chance)%", systemImage: "drop.fill")
                                        .font(.caption2)
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                                if let uv = day.uvIndex {
                                    Text("UV \(uv)")
                                        .font(.caption2)
                                        .foregroundStyle(.white.opacity(0.78))
                                }
                            }
                            .frame(width: 58)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)
            }
        }
        .weatherPanel()
    }

    private func currentDetails(_ conditions: WeatherConditions) -> some View {
        let current = conditions.current
        let today = conditions.daily.first
        return VStack(alignment: .leading, spacing: 16) {
            Text("Weather details")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 18) {
                detail("Humidity", value: "\(current.humidityPercent)%", symbol: "humidity.fill")
                detail("Wind", value: windDescription(current), symbol: "wind")
                detail("Gusts", value: "\(Int((current.windGustMPH ?? current.windMPH).rounded())) mph", symbol: "wind")
                detail("UV index", value: "\(current.uvIndex)", symbol: "sun.max.fill")
                detail("Dew point", value: "\(Int(current.dewPointF.rounded()))°", symbol: "drop.degreesign.fill")
                detail("Pressure", value: String(format: "%.2f inHg", current.pressureInHg), symbol: "barometer")
                detail("Visibility", value: "\(Int(current.visibilityMiles.rounded())) mi", symbol: "eye.fill")
                detail(
                    "Precipitation",
                    value: current.precipitationInches.map { String(format: "%.2f in", $0) }
                        ?? current.precipitationChance.map { "\($0)% chance" }
                        ?? "—",
                    symbol: "drop.fill"
                )
                detail("Sunrise", value: today?.sunrise ?? "—", symbol: "sunrise.fill")
                detail("Sunset", value: today?.sunset ?? "—", symbol: "sunset.fill")
            }
        }
        .weatherPanel()
    }

    private func detail(_ title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.76))
            Text(value)
                .font(.title3.weight(.semibold))
                .minimumScaleFactor(0.8)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func windDescription(_ current: CurrentWeatherData) -> String {
        let speed = "\(Int(current.windMPH.rounded())) mph"
        guard let direction = current.windDirectionDegrees else { return speed }
        let compass = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int(((direction + 22.5).truncatingRemainder(dividingBy: 360)) / 45)
        return "\(speed) \(compass[index])"
    }

    private func attribution(_ conditions: WeatherConditions) -> some View {
        VStack(spacing: 10) {
            if let apple = conditions.appleAttribution {
                HStack {
                    AsyncImage(url: apple.darkMarkURL) { image in
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 120, maxHeight: 28)
                    } placeholder: {
                        Text("Apple Weather")
                            .font(.caption.weight(.medium))
                    }
                    Spacer()
                    Link("Legal", destination: apple.legalPageURL)
                        .font(.caption)
                }
            } else if let url = URL(string: "https://open-meteo.com/") {
                Link("Weather data by Open-Meteo", destination: url)
                    .font(.caption)
            }

            if let photoLicense = URL(string: "https://unsplash.com/license") {
                Link("Background photos from Unsplash", destination: photoLicense)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, 4)
    }

    private var unavailable: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.largeTitle)
            Text("Weather unavailable")
                .font(.title2.weight(.semibold))
            Text(model.errorMessage ?? "Connect to the internet to load weather.")
                .font(.body)
                .foregroundStyle(.white.opacity(0.82))
            Button("Try again") {
                Task { await model.refresh() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.white.opacity(0.22))
            .disabled(model.isRefreshing)
        }
        .padding(.vertical, 48)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

@MainActor
private final class WeatherViewModel: ObservableObject {
    @Published private(set) var conditions: WeatherConditions?
    @Published private(set) var currentLocation: WeatherLocation
    @Published private(set) var savedLocations: [WeatherLocation]
    @Published private(set) var updatedAt: Date?
    @Published private(set) var isRefreshing = false
    @Published private(set) var errorMessage: String?

    private let userDefaults = UserDefaults.standard
    private let savedLocationsKey = "laWeather.savedLocations"
    private let selectedLocationKey = "laWeather.selectedLocation"
    private var activeRequestID: UUID?

    init() {
        let saved: [WeatherLocation]
        if let data = UserDefaults.standard.data(forKey: "laWeather.savedLocations"),
           let decoded = try? JSONDecoder().decode([WeatherLocation].self, from: data),
           !decoded.isEmpty {
            saved = decoded
        } else {
            saved = [.losAngeles]
        }
        self.savedLocations = saved
        let selectedID = UserDefaults.standard.string(forKey: "laWeather.selectedLocation")
        self.currentLocation = saved.first(where: { $0.id == selectedID }) ?? saved[0]
    }

    func select(_ location: WeatherLocation) async {
        let selected = savedLocations.first(where: { $0.id == location.id }) ?? location
        if !savedLocations.contains(where: { $0.id == selected.id }) {
            savedLocations.append(selected)
            if let data = try? JSONEncoder().encode(savedLocations) {
                userDefaults.set(data, forKey: savedLocationsKey)
            }
        }
        currentLocation = selected
        userDefaults.set(selected.id, forKey: selectedLocationKey)
        conditions = nil
        errorMessage = nil
        await refresh()
    }

    func refresh() async {
        let requestID = UUID()
        activeRequestID = requestID
        isRefreshing = true
        defer {
            if activeRequestID == requestID {
                isRefreshing = false
            }
        }

        do {
            let response = try await WeatherProviderClient().fetch(for: currentLocation)
            guard activeRequestID == requestID else { return }
            conditions = response
            updatedAt = Date()
            errorMessage = nil
        } catch {
            guard activeRequestID == requestID else { return }
            errorMessage = error.localizedDescription
        }
    }
}

private struct LocationSearchView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var results: [WeatherLocation] = []
    @State private var isSearching = false
    @State private var errorMessage: String?

    let onSelect: (WeatherLocation) -> Void

    var body: some View {
        NavigationStack {
            List {
                if isSearching {
                    HStack {
                        ProgressView()
                        Text("Searching places…")
                            .foregroundStyle(.secondary)
                    }
                } else if let errorMessage {
                    ContentUnavailableView(
                        "Search unavailable",
                        systemImage: "map",
                        description: Text(errorMessage)
                    )
                } else if results.isEmpty, query.count >= 2 {
                    ContentUnavailableView.search(text: query)
                } else if results.isEmpty {
                    ContentUnavailableView(
                        "Search for a place",
                        systemImage: "magnifyingglass",
                        description: Text("Find a city, neighborhood, or landmark.")
                    )
                }

                ForEach(results) { location in
                    Button {
                        onSelect(location)
                        dismiss()
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(location.name)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(location.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Add a location")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "City or place")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .task(id: query) {
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.count >= 2 else {
                results = []
                errorMessage = nil
                return
            }
            do {
                try await Task.sleep(nanoseconds: 350_000_000)
            } catch {
                return
            }
            await searchPlaces(trimmed)
        }
    }

    @MainActor
    private func searchPlaces(_ query: String) async {
        isSearching = true
        errorMessage = nil
        defer { isSearching = false }

        var request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.resultTypes = [.address, .pointOfInterest]

        do {
            let response = try await MKLocalSearch(request: request).start()
            guard !Task.isCancelled else { return }
            results = response.mapItems.map { item in
                let placemark = item.placemark
                let name = placemark.locality ?? placemark.name ?? item.name ?? query
                let detail = [placemark.administrativeArea, placemark.country]
                    .compactMap { $0 }
                    .filter { $0 != name }
                    .joined(separator: ", ")
                return WeatherLocation(
                    name: name,
                    detail: detail.isEmpty ? "Weather location" : detail,
                    latitude: placemark.coordinate.latitude,
                    longitude: placemark.coordinate.longitude
                )
            }
        } catch {
            guard !Task.isCancelled else { return }
            results = []
            errorMessage = error.localizedDescription
        }
    }
}

private struct WeatherBackdrop: View {
    let kind: WeatherKind?

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.12, green: 0.31, blue: 0.51), Color(red: 0.06, green: 0.12, blue: 0.27)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                if let url = kind?.backgroundURL {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: geometry.size.width, height: geometry.size.height)
                                .clipped()
                        }
                    }
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .transition(.opacity)
                }

                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.48), location: 0),
                        .init(color: .black.opacity(0.22), location: 0.48),
                        .init(color: .black.opacity(0.54), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
    }
}

private struct WeatherPanel: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(.white.opacity(0.16), lineWidth: 1)
            }
    }
}

private struct LiquidGlassControlSurface: ViewModifier {
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular.interactive(), in: Circle())
        } else {
            content.background(.ultraThinMaterial, in: Circle())
        }
        #else
        content.background(.ultraThinMaterial, in: Circle())
        #endif
    }
}

private struct LiquidGlassSwitcherSelection: ViewModifier {
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular.interactive(), in: Capsule())
        } else {
            content
                .background(.ultraThinMaterial, in: Capsule())
                .overlay {
                    Capsule().stroke(.white.opacity(0.22), lineWidth: 1)
                }
        }
        #else
        content
            .background(.ultraThinMaterial, in: Capsule())
            .overlay {
                Capsule().stroke(.white.opacity(0.22), lineWidth: 1)
            }
        #endif
    }
}

private extension View {
    func weatherPanel() -> some View {
        modifier(WeatherPanel())
    }
}
