import CoreLocation
import Foundation
import WeatherKit

struct WeatherLocation: Codable, Hashable, Identifiable {
    let name: String
    let detail: String
    let latitude: Double
    let longitude: Double

    var id: String { "\(latitude),\(longitude)" }
    var subtitle: String { detail }

    static let losAngeles = WeatherLocation(
        name: "Los Angeles",
        detail: "California",
        latitude: 34.0522,
        longitude: -118.2437
    )
}

enum WeatherSource: Equatable {
    case appleWeather
    case openMeteo
}

enum WeatherKind {
    case clear
    case cloudy
    case rain
    case snow
    case fog
    case storm
    case night

    static func from(symbolName: String, isDaylight: Bool) -> WeatherKind {
        let symbol = symbolName.lowercased()
        if symbol.contains("bolt") || symbol.contains("thunder") { return .storm }
        if symbol.contains("snow") || symbol.contains("sleet") { return .snow }
        if symbol.contains("rain") || symbol.contains("drizzle") { return .rain }
        if symbol.contains("fog") || symbol.contains("haze") { return .fog }
        if !isDaylight { return .night }
        if symbol.contains("cloud") { return .cloudy }
        return .clear
    }

    var backgroundURL: URL? {
        let photoID: String
        switch self {
        case .clear:
            photoID = "photo-1507525428034-b723cf961d3e"
        case .cloudy:
            photoID = "photo-1499346030926-9a72daac6c63"
        case .rain:
            photoID = "photo-1519692933481-e162a57d6721"
        case .snow:
            photoID = "photo-1418985991508-e47386d96a71"
        case .fog:
            photoID = "photo-1470071459604-3b5ec3a7fe05"
        case .storm:
            photoID = "photo-1527482797697-8795b05a13fe"
        case .night:
            photoID = "photo-1519681393784-d120267933ba"
        }
        return URL(string: "https://images.unsplash.com/\(photoID)?auto=format&fit=crop&w=2000&q=85")
    }
}

struct WeatherConditions {
    let current: CurrentWeatherData
    let hourly: [HourlyWeatherData]
    let daily: [DailyWeatherData]
    let source: WeatherSource
    let fallbackNotice: String?
    let appleAttribution: AppleWeatherAttribution?
}

struct CurrentWeatherData {
    let temperatureF: Double
    let feelsLikeF: Double
    let humidityPercent: Int
    let windMPH: Double
    let windDirectionDegrees: Double?
    let windGustMPH: Double?
    let dewPointF: Double
    let pressureInHg: Double
    let visibilityMiles: Double
    let uvIndex: Int
    let precipitationInches: Double?
    let precipitationChance: Int?
    let isDaylight: Bool
    let condition: String
    let symbolName: String

    var kind: WeatherKind {
        WeatherKind.from(symbolName: symbolName, isDaylight: isDaylight)
    }
}

struct HourlyWeatherData: Identifiable {
    let id: String
    let label: String
    let temperatureF: Double
    let precipitationChance: Int?
    let symbolName: String
}

struct DailyWeatherData: Identifiable {
    let id: String
    let label: String
    let lowF: Double
    let highF: Double
    let precipitationChance: Int?
    let uvIndex: Int?
    let sunrise: String?
    let sunset: String?
    let symbolName: String
}

struct AppleWeatherAttribution {
    let lightMarkURL: URL
    let darkMarkURL: URL
    let legalPageURL: URL
}

struct WeatherProviderClient {
    func fetch(for location: WeatherLocation) async throws -> WeatherConditions {
        do {
            return try await AppleWeatherProvider().fetch(for: location)
        } catch {
            let appleFailure = error.localizedDescription
            do {
                let conditions = try await OpenMeteoProvider().fetch(for: location)
                return WeatherConditions(
                    current: conditions.current,
                    hourly: conditions.hourly,
                    daily: conditions.daily,
                    source: .openMeteo,
                    fallbackNotice: "Apple WeatherKit is unavailable; showing Open-Meteo data.",
                    appleAttribution: nil
                )
            } catch {
                throw WeatherProviderError.bothProvidersFailed(
                    apple: appleFailure,
                    backup: error.localizedDescription
                )
            }
        }
    }
}

private struct AppleWeatherProvider {
    func fetch(for location: WeatherLocation) async throws -> WeatherConditions {
        let point = CLLocation(latitude: location.latitude, longitude: location.longitude)
        let service = WeatherService.shared
        let (current, hourly, daily) = try await service.weather(
            for: point,
            including: .current,
            .hourly,
            .daily
        )
        let attribution = try await service.attribution

        let currentData = CurrentWeatherData(
            temperatureF: current.temperature.converted(to: .fahrenheit).value,
            feelsLikeF: current.apparentTemperature.converted(to: .fahrenheit).value,
            humidityPercent: Int((current.humidity * 100).rounded()),
            windMPH: current.wind.speed.converted(to: .milesPerHour).value,
            windDirectionDegrees: current.wind.direction.converted(to: .degrees).value,
            windGustMPH: current.wind.gust?.converted(to: .milesPerHour).value,
            dewPointF: current.dewPoint.converted(to: .fahrenheit).value,
            pressureInHg: current.pressure.converted(to: .inchesOfMercury).value,
            visibilityMiles: current.visibility.converted(to: .miles).value,
            uvIndex: current.uvIndex.value,
            precipitationInches: nil,
            precipitationChance: hourly.first.map { Int(($0.precipitationChance * 100).rounded()) },
            isDaylight: current.isDaylight,
            condition: current.condition.description,
            symbolName: current.symbolName
        )

        let hourlyData = hourly.prefix(24).map { hour in
            HourlyWeatherData(
                id: hour.date.description,
                label: hour.date.formatted(date: .omitted, time: .shortened),
                temperatureF: hour.temperature.converted(to: .fahrenheit).value,
                precipitationChance: Int((hour.precipitationChance * 100).rounded()),
                symbolName: hour.symbolName
            )
        }

        let dailyData = daily.prefix(10).map { day in
            DailyWeatherData(
                id: day.date.description,
                label: day.date.formatted(.dateTime.weekday(.abbreviated)),
                lowF: day.lowTemperature.converted(to: .fahrenheit).value,
                highF: day.highTemperature.converted(to: .fahrenheit).value,
                precipitationChance: Int((day.precipitationChance * 100).rounded()),
                uvIndex: day.uvIndex.value,
                sunrise: day.sun.sunrise?.formatted(date: .omitted, time: .shortened),
                sunset: day.sun.sunset?.formatted(date: .omitted, time: .shortened),
                symbolName: day.symbolName
            )
        }

        return WeatherConditions(
            current: currentData,
            hourly: hourlyData,
            daily: dailyData,
            source: .appleWeather,
            fallbackNotice: nil,
            appleAttribution: AppleWeatherAttribution(
                lightMarkURL: attribution.combinedMarkLightURL,
                darkMarkURL: attribution.combinedMarkDarkURL,
                legalPageURL: attribution.legalPageURL
            )
        )
    }
}

private struct OpenMeteoProvider {
    func fetch(for location: WeatherLocation) async throws -> WeatherConditions {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.open-meteo.com"
        components.path = "/v1/forecast"
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(location.latitude)),
            URLQueryItem(name: "longitude", value: String(location.longitude)),
            URLQueryItem(
                name: "current",
                value: "temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m,wind_direction_10m,wind_gusts_10m,dew_point_2m,pressure_msl,visibility,uv_index"
            ),
            URLQueryItem(
                name: "hourly",
                value: "temperature_2m,precipitation_probability,weather_code,is_day"
            ),
            URLQueryItem(
                name: "daily",
                value: "temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_probability_max,weather_code"
            ),
            URLQueryItem(name: "temperature_unit", value: "fahrenheit"),
            URLQueryItem(name: "wind_speed_unit", value: "mph"),
            URLQueryItem(name: "precipitation_unit", value: "inch"),
            URLQueryItem(name: "pressure_unit", value: "inHg"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: "10")
        ]
        guard let url = components.url else { throw WeatherProviderError.invalidURL }

        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 20
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw WeatherProviderError.invalidResponse
        }
        guard (200..<300).contains(response.statusCode) else {
            throw WeatherProviderError.httpStatus(response.statusCode)
        }

        let payload: OpenMeteoResponse
        do {
            payload = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
        } catch let error as DecodingError {
            throw openMeteoDecodingFailure(error)
        }

        let timeZone = TimeZone(identifier: payload.timezone) ?? .current
        let hours = payload.hourly.time.indices.compactMap { index -> HourlyWeatherData? in
            guard payload.hourly.temperature2m.indices.contains(index),
                  payload.hourly.weatherCode.indices.contains(index),
                  payload.hourly.isDay.indices.contains(index),
                  payload.hourly.precipitationProbability.indices.contains(index)
            else {
                return nil
            }
            let code = payload.hourly.weatherCode[index]
            return HourlyWeatherData(
                id: payload.hourly.time[index],
                label: Self.hourLabel(payload.hourly.time[index]),
                temperatureF: payload.hourly.temperature2m[index],
                precipitationChance: payload.hourly.precipitationProbability[index],
                symbolName: Self.symbol(for: code, isDay: payload.hourly.isDay[index] == 1)
            )
        }
        let days = payload.daily.time.indices.compactMap { index -> DailyWeatherData? in
            guard payload.daily.temperature2mMin.indices.contains(index),
                  payload.daily.temperature2mMax.indices.contains(index),
                  payload.daily.weatherCode.indices.contains(index)
            else {
                return nil
            }
            let code = payload.daily.weatherCode[index]
            return DailyWeatherData(
                id: payload.daily.time[index],
                label: Self.weekdayLabel(payload.daily.time[index], timeZone: timeZone),
                lowF: payload.daily.temperature2mMin[index],
                highF: payload.daily.temperature2mMax[index],
                precipitationChance: payload.daily.precipitationProbabilityMax[safe: index].flatMap { $0 },
                uvIndex: payload.daily.uvIndexMax[safe: index].flatMap { $0 }.map { Int($0.rounded()) },
                sunrise: payload.daily.sunrise[safe: index] ?? nil,
                sunset: payload.daily.sunset[safe: index] ?? nil,
                symbolName: Self.symbol(for: code, isDay: true)
            )
        }

        let current = payload.current
        return WeatherConditions(
            current: CurrentWeatherData(
                temperatureF: current.temperature2m,
                feelsLikeF: current.apparentTemperature,
                humidityPercent: current.relativeHumidity2m,
                windMPH: current.windSpeed10m,
                windDirectionDegrees: current.windDirection10m,
                windGustMPH: current.windGusts10m,
                dewPointF: current.dewPoint2m,
                pressureInHg: current.pressureMsl,
                visibilityMiles: current.visibility / 1609.344,
                uvIndex: Int(current.uvIndex.rounded()),
                precipitationInches: current.precipitation,
                precipitationChance: hours.first?.precipitationChance,
                isDaylight: current.isDay == 1,
                condition: Self.description(for: current.weatherCode),
                symbolName: Self.symbol(for: current.weatherCode, isDay: current.isDay == 1)
            ),
            hourly: hours,
            daily: days,
            source: .openMeteo,
            fallbackNotice: nil,
            appleAttribution: nil
        )
    }

    private static func hourLabel(_ value: String) -> String {
        guard let hour = Int(value.dropFirst(11).prefix(2)) else { return "—" }
        let period = hour < 12 ? "AM" : "PM"
        let hour12 = hour % 12 == 0 ? 12 : hour % 12
        return "\(hour12) \(period)"
    }

    private static func weekdayLabel(_ value: String, timeZone: TimeZone) -> String {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.timeZone = timeZone
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: value) else { return String(value.prefix(3)) }
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.timeZone = timeZone
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private static func description(for code: Int) -> String {
        switch code {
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

    private static func symbol(for code: Int, isDay: Bool) -> String {
        switch code {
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
}

private struct OpenMeteoResponse: Decodable {
    let timezone: String
    let current: OpenMeteoCurrent
    let hourly: OpenMeteoHourly
    let daily: OpenMeteoDaily
}

private struct OpenMeteoCurrent: Decodable {
    let temperature2m: Double
    let relativeHumidity2m: Int
    let apparentTemperature: Double
    let isDay: Int
    let precipitation: Double
    let weatherCode: Int
    let windSpeed10m: Double
    let windDirection10m: Double
    let windGusts10m: Double
    let dewPoint2m: Double
    let pressureMsl: Double
    let visibility: Double
    let uvIndex: Double

    enum CodingKeys: String, CodingKey {
        case temperature2m = "temperature_2m"
        case relativeHumidity2m = "relative_humidity_2m"
        case apparentTemperature = "apparent_temperature"
        case isDay = "is_day"
        case precipitation
        case weatherCode = "weather_code"
        case windSpeed10m = "wind_speed_10m"
        case windDirection10m = "wind_direction_10m"
        case windGusts10m = "wind_gusts_10m"
        case dewPoint2m = "dew_point_2m"
        case pressureMsl = "pressure_msl"
        case visibility
        case uvIndex = "uv_index"
    }
}

private struct OpenMeteoHourly: Decodable {
    let time: [String]
    let temperature2m: [Double]
    let precipitationProbability: [Int?]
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

private struct OpenMeteoDaily: Decodable {
    let time: [String]
    let temperature2mMin: [Double]
    let temperature2mMax: [Double]
    let sunrise: [String?]
    let sunset: [String?]
    let uvIndexMax: [Double?]
    let precipitationProbabilityMax: [Int?]
    let weatherCode: [Int]

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2mMin = "temperature_2m_min"
        case temperature2mMax = "temperature_2m_max"
        case sunrise
        case sunset
        case uvIndexMax = "uv_index_max"
        case precipitationProbabilityMax = "precipitation_probability_max"
        case weatherCode = "weather_code"
    }
}

private enum WeatherProviderError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpStatus(Int)
    case decoding(String)
    case bothProvidersFailed(apple: String, backup: String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            "The weather service URL is invalid."
        case .invalidResponse:
            "The weather service returned an invalid response."
        case .httpStatus(let status):
            "The weather service returned status \(status)."
        case .decoding(let message):
            message
        case .bothProvidersFailed(let apple, let backup):
            "Apple WeatherKit failed (\(apple)); the backup provider failed (\(backup))."
        }
    }
}

private func openMeteoDecodingFailure(_ error: DecodingError) -> WeatherProviderError {
    func fieldPath(_ codingPath: [any CodingKey]) -> String {
        codingPath.map(\.stringValue).joined(separator: ".")
    }

    switch error {
    case let .keyNotFound(key, context):
        let path = fieldPath(context.codingPath + [key])
        return .decoding("The Open-Meteo response is missing '\(path)'.")
    case let .valueNotFound(_, context):
        return .decoding("The Open-Meteo response has no value for '\(fieldPath(context.codingPath))'.")
    case let .typeMismatch(_, context):
        return .decoding("The Open-Meteo response has an invalid value for '\(fieldPath(context.codingPath))'.")
    case let .dataCorrupted(context):
        return .decoding("The Open-Meteo response is invalid at '\(fieldPath(context.codingPath))'.")
    @unknown default:
        return .decoding("The Open-Meteo response has an unsupported format.")
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
