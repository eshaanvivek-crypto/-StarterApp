import Combine
import Foundation
import SwiftUI

struct WeatherDashboardView: View {
    @StateObject private var model = WeatherViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header

                if let conditions = model.conditions {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .top, spacing: 28) {
                            VStack(alignment: .leading, spacing: 28) {
                                currentWeather(conditions)
                                currentDetails(conditions)
                            }
                            .frame(minWidth: 300, maxWidth: 460, alignment: .topLeading)

                            VStack(alignment: .leading, spacing: 28) {
                                hourlyForecast
                                attribution
                            }
                            .frame(minWidth: 320, maxWidth: 460, alignment: .topLeading)
                        }
                        .frame(maxWidth: 948, alignment: .center)

                        VStack(alignment: .leading, spacing: 28) {
                            currentWeather(conditions)
                            hourlyForecast
                            currentDetails(conditions)
                            attribution
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                } else if model.isRefreshing {
                    ProgressView("Fetching current conditions…")
                        .tint(.white)
                        .frame(maxWidth: .infinity, minHeight: 240)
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
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 36)
            .frame(maxWidth: 1000)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .background {
            LinearGradient(
                colors: WeatherAppearance.colors(for: model.conditions?.current.weatherCode),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
        .refreshable { await model.refresh() }
        .task {
            await model.refresh()
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: 15 * 60 * 1_000_000_000)
                } catch {
                    return
                }
                await model.refresh()
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text("LOS ANGELES")
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.78))
                Text("California")
                    .font(.title2.weight(.semibold))
                if let updatedAt = model.updatedAt {
                    Text("Updated \(updatedAt.formatted(date: .omitted, time: .shortened))")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.72))
                } else {
                    Text("Live conditions")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.72))
                }
            }

            Spacer()

            Button {
                Task { await model.refresh() }
            } label: {
                Group {
                    if model.isRefreshing {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.title3.weight(.semibold))
                    }
                }
                .frame(width: 46, height: 46)
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .modifier(LiquidGlassRefreshSurface())
            .accessibilityLabel("Refresh weather")
            .disabled(model.isRefreshing)
        }
    }

    private func currentWeather(_ conditions: WeatherConditions) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: WeatherAppearance.symbol(
                for: conditions.current.weatherCode,
                isDay: conditions.current.isDay == 1
            ))
            .symbolRenderingMode(.hierarchical)
            .font(.system(size: 48, weight: .light))
            .padding(.bottom, 4)
            .accessibilityHidden(true)

            Text("\(Int(conditions.current.temperature2m.rounded()))°")
                .font(.system(size: 92, weight: .thin, design: .rounded))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
                .accessibilityLabel("\(Int(conditions.current.temperature2m.rounded())) degrees Fahrenheit")

            Text(WeatherAppearance.description(for: conditions.current.weatherCode))
                .font(.title2.weight(.medium))

            Text("Feels like \(Int(conditions.current.apparentTemperature.rounded()))°")
                .font(.body)
                .foregroundStyle(.white.opacity(0.78))
        }
        .padding(.top, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var hourlyForecast: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Next hours")
                .font(.headline)

            if model.forecastHours.isEmpty {
                Text("Hourly forecast is temporarily unavailable.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.78))
            } else {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: 22) {
                        ForEach(model.forecastHours) { hour in
                            VStack(spacing: 12) {
                                Text(hour.label)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.white.opacity(0.78))
                                Image(systemName: WeatherAppearance.symbol(
                                    for: hour.weatherCode,
                                    isDay: hour.isDay == 1
                                ))
                                .font(.title3)
                                .symbolRenderingMode(.hierarchical)
                                .accessibilityHidden(true)
                                Text("\(Int(hour.temperature.rounded()))°")
                                    .font(.body.weight(.semibold))
                                if hour.precipitationProbability > 0 {
                                    Label(
                                        "\(hour.precipitationProbability)%",
                                        systemImage: "drop.fill"
                                    )
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.78))
                                    .labelStyle(.titleAndIcon)
                                } else {
                                    Text(" ")
                                        .font(.caption2)
                                }
                            }
                            .frame(width: 52)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)
            }
        }
        .weatherContentSurface()
    }

    private func currentDetails(_ conditions: WeatherConditions) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Current conditions")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                detail(
                    title: "Humidity",
                    value: "\(conditions.current.relativeHumidity2m)%",
                    symbol: "humidity.fill"
                )
                detail(
                    title: "Wind",
                    value: "\(Int(conditions.current.windSpeed10m.rounded())) mph",
                    symbol: "wind"
                )
                detail(
                    title: "Precipitation",
                    value: String(format: "%.2f in", conditions.current.precipitation),
                    symbol: "drop.fill"
                )
                detail(
                    title: "Daylight",
                    value: conditions.current.isDay == 1 ? "Daytime" : "Nighttime",
                    symbol: conditions.current.isDay == 1 ? "sun.max.fill" : "moon.fill"
                )
            }
        }
        .weatherContentSurface()
    }

    private func detail(title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.74))
            Text(value)
                .font(.title3.weight(.semibold))
                .minimumScaleFactor(0.8)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var unavailable: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.largeTitle)
            Text("Weather unavailable")
                .font(.title2.weight(.semibold))
            Text(model.errorMessage ?? "Connect to the internet to load current conditions for Los Angeles.")
                .font(.body)
                .foregroundStyle(.white.opacity(0.8))
            Button("Try again") {
                Task { await model.refresh() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.white.opacity(0.22))
            .disabled(model.isRefreshing)
        }
        .padding(.vertical, 56)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var attribution: some View {
        Group {
            if let url = URL(string: "https://open-meteo.com/") {
                Link("Weather data by Open-Meteo", destination: url)
            }
        }
        .font(.caption)
        .foregroundStyle(.white.opacity(0.72))
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, 2)
    }
}

@MainActor
private final class WeatherViewModel: ObservableObject {
    @Published private(set) var conditions: WeatherConditions?
    @Published private(set) var updatedAt: Date?
    @Published private(set) var isRefreshing = false
    @Published private(set) var errorMessage: String?

    var forecastHours: [ForecastHour] {
        guard let conditions else { return [] }

        let currentHour = String(conditions.current.time.prefix(13))
        let start = conditions.hourly.time.firstIndex {
            String($0.prefix(13)) == currentHour
        } ?? conditions.hourly.time.firstIndex {
            $0 >= conditions.current.time
        } ?? 0

        return (start..<min(start + 6, conditions.hourly.time.count)).compactMap { index in
            guard conditions.hourly.temperature2m.indices.contains(index),
                  conditions.hourly.weatherCode.indices.contains(index),
                  conditions.hourly.isDay.indices.contains(index),
                  conditions.hourly.precipitationProbability.indices.contains(index)
            else {
                return nil
            }
            return ForecastHour(
                time: conditions.hourly.time[index],
                temperature: conditions.hourly.temperature2m[index],
                weatherCode: conditions.hourly.weatherCode[index],
                isDay: conditions.hourly.isDay[index],
                precipitationProbability: conditions.hourly.precipitationProbability[index]
            )
        }
    }

    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            conditions = try await OpenMeteoClient().fetchLosAngelesWeather()
            updatedAt = Date()
            errorMessage = nil
        } catch {
            let reason = error.localizedDescription
            if conditions == nil {
                errorMessage = "Couldn't load live weather: \(reason)"
            } else {
                errorMessage = "Refresh failed: \(reason). Showing the last successful update."
            }
        }
    }
}

private struct OpenMeteoClient {
    func fetchLosAngelesWeather() async throws -> WeatherConditions {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.open-meteo.com"
        components.path = "/v1/forecast"
        components.queryItems = [
            URLQueryItem(name: "latitude", value: "34.0522"),
            URLQueryItem(name: "longitude", value: "-118.2437"),
            URLQueryItem(
                name: "current",
                value: "temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m"
            ),
            URLQueryItem(
                name: "hourly",
                value: "temperature_2m,precipitation_probability,weather_code,is_day"
            ),
            URLQueryItem(name: "temperature_unit", value: "fahrenheit"),
            URLQueryItem(name: "wind_speed_unit", value: "mph"),
            URLQueryItem(name: "precipitation_unit", value: "inch"),
            URLQueryItem(name: "timezone", value: "America/Los_Angeles"),
            URLQueryItem(name: "forecast_days", value: "2")
        ]
        guard let url = components.url else { throw WeatherServiceError.invalidURL }

        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 20
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw WeatherServiceError.invalidResponse
        }
        guard (200..<300).contains(response.statusCode) else {
            throw WeatherServiceError.httpStatus(response.statusCode)
        }

        do {
            return try JSONDecoder().decode(WeatherConditions.self, from: data)
        } catch let error as DecodingError {
            throw weatherDecodingFailure(error)
        }
    }
}

private func weatherDecodingFailure(_ error: DecodingError) -> WeatherServiceError {
    func fieldPath(_ codingPath: [any CodingKey]) -> String {
        codingPath.map(\.stringValue).joined(separator: ".")
    }

    switch error {
    case let .keyNotFound(key, context):
        let path = fieldPath(context.codingPath + [key])
        return .decoding("The weather response is missing '\(path)'.")
    case let .valueNotFound(_, context):
        return .decoding("The weather response has no value for '\(fieldPath(context.codingPath))'.")
    case let .typeMismatch(_, context):
        return .decoding("The weather response has an invalid value for '\(fieldPath(context.codingPath))'.")
    case let .dataCorrupted(context):
        return .decoding("The weather response is invalid at '\(fieldPath(context.codingPath))'.")
    @unknown default:
        return .decoding("The weather response has an unsupported format.")
    }
}

private enum WeatherServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpStatus(Int)
    case decoding(String)

    var errorDescription: String? {
        return switch self {
        case .invalidURL:
            "The weather service URL is invalid."
        case .invalidResponse:
            "The weather service returned an invalid response."
        case .httpStatus(let status):
            "The weather service returned status \(status)."
        case .decoding(let message):
            message
        }
    }
}

private struct WeatherConditions: Decodable {
    let current: CurrentConditions
    let hourly: HourlyConditions
}

private struct CurrentConditions: Decodable {
    let time: String
    let temperature2m: Double
    let relativeHumidity2m: Int
    let apparentTemperature: Double
    let isDay: Int
    let precipitation: Double
    let weatherCode: Int
    let windSpeed10m: Double

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2m = "temperature_2m"
        case relativeHumidity2m = "relative_humidity_2m"
        case apparentTemperature = "apparent_temperature"
        case isDay = "is_day"
        case precipitation
        case weatherCode = "weather_code"
        case windSpeed10m = "wind_speed_10m"
    }
}

private struct HourlyConditions: Decodable {
    let time: [String]
    let temperature2m: [Double]
    let precipitationProbability: [Int]
    let weatherCode: [Int]
    let isDay: [Int]

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2m = "temperature_2m"
        case precipitationProbability = "precipitation_probability"
        case weatherCode = "weather_code"
        case isDay = "is_day"
    }
}

private struct ForecastHour: Identifiable {
    let time: String
    let temperature: Double
    let weatherCode: Int
    let isDay: Int
    let precipitationProbability: Int

    var id: String { time }
    var label: String {
        guard let hour = Int(time.dropFirst(11).prefix(2)) else { return "—" }
        let period = hour < 12 ? "AM" : "PM"
        let hour12 = hour % 12 == 0 ? 12 : hour % 12
        return "\(hour12) \(period)"
    }
}

private enum WeatherAppearance {
    static func description(for code: Int) -> String {
        return switch code {
        case 0: "Clear sky"
        case 1: "Mainly clear"
        case 2: "Partly cloudy"
        case 3: "Overcast"
        case 45, 48: "Fog"
        case 51, 53, 55: "Drizzle"
        case 56, 57: "Freezing drizzle"
        case 61, 63, 65: "Rain"
        case 66, 67: "Freezing rain"
        case 71, 73, 75: "Snow"
        case 77: "Snow grains"
        case 80, 81, 82: "Rain showers"
        case 85, 86: "Snow showers"
        case 95, 96, 97, 99: "Thunderstorm"
        default: "Current conditions"
        }
    }

    static func symbol(for code: Int, isDay: Bool) -> String {
        return switch code {
        case 0: isDay ? "sun.max.fill" : "moon.stars.fill"
        case 1, 2: isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case 3: "cloud.fill"
        case 45, 48: "cloud.fog.fill"
        case 51, 53, 55: "cloud.drizzle.fill"
        case 56, 57, 66, 67: "cloud.sleet.fill"
        case 61, 63: "cloud.rain.fill"
        case 65, 80, 81, 82: "cloud.heavyrain.fill"
        case 71, 73, 75, 77, 85, 86: "cloud.snow.fill"
        case 95, 96, 97, 99: "cloud.bolt.rain.fill"
        default: "cloud.fill"
        }
    }

    static func colors(for code: Int?) -> [Color] {
        guard let code else {
            return [Color(red: 0.13, green: 0.39, blue: 0.63), Color(red: 0.20, green: 0.57, blue: 0.72)]
        }
        return switch code {
        case 45, 48, 51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82, 95, 96, 97, 99:
            [Color(red: 0.13, green: 0.22, blue: 0.39), Color(red: 0.22, green: 0.36, blue: 0.53)]
        case 71, 73, 75, 77, 85, 86:
            [Color(red: 0.20, green: 0.36, blue: 0.52), Color(red: 0.35, green: 0.52, blue: 0.66)]
        default:
            [Color(red: 0.13, green: 0.39, blue: 0.63), Color(red: 0.20, green: 0.57, blue: 0.72)]
        }
    }
}

private struct WeatherContentSurface: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(.white.opacity(0.12), lineWidth: 1)
            }
    }
}

private struct LiquidGlassRefreshSurface: ViewModifier {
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

private extension View {
    func weatherContentSurface() -> some View {
        modifier(WeatherContentSurface())
    }
}
