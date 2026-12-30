import Foundation

/// Current conditions for a spot from the National Weather Service (api.weather.gov): public domain,
/// no key, commercial use allowed. Temperature, wind and sky come from the hourly forecast for the
/// spot's own grid square; pressure from the nearest reporting station. Sun times are computed here.
enum WeatherService {
    struct Snapshot: Hashable {
        let temperatureF: Double
        let condition: String
        let windMph: Int
        let windCardinal: String
        let pressureInHg: Double?
        let sunrise: Date?
        let sunset: Date?
    }

    enum WeatherError: Error { case badResponse, noData }

    struct Points: Decodable {
        struct Properties: Decodable {
            let forecastHourly: URL
            let observationStations: URL
        }
        let properties: Properties
    }

    struct Hourly: Decodable {
        struct Properties: Decodable { let periods: [Period] }
        struct Period: Decodable {
            let endTime: Date
            let temperature: Double
            let temperatureUnit: String
            let windSpeed: String?
            let windDirection: String?
            let shortForecast: String
        }
        let properties: Properties
    }

    struct Stations: Decodable { let observationStations: [URL] }

    struct Observation: Decodable {
        struct Value: Decodable { let value: Double? }
        struct Properties: Decodable {
            let barometricPressure: Value?
            let seaLevelPressure: Value?
        }
        let properties: Properties
    }

    static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    static func fetch(latitude: Double, longitude: Double) async throws -> Snapshot {
        // The service rejects more than four decimals.
        let point = String(format: "%.4f,%.4f", locale: Locale(identifier: "en_US_POSIX"), latitude, longitude)
        let points: Points = try await get(URL(string: "https://api.weather.gov/points/\(point)")!)
        async let pressure = nearestPressure(points.properties.observationStations)
        let hourly: Hourly = try await get(points.properties.forecastHourly)
        return try snapshot(hourly: hourly, pressurePa: await pressure, latitude: latitude, longitude: longitude)
    }

    static func snapshot(hourly: Hourly, pressurePa: Double?, latitude: Double, longitude: Double, now: Date = .now) throws -> Snapshot {
        guard let p = hourly.properties.periods.first(where: { $0.endTime > now }) else { throw WeatherError.noData }
        let sun = SunTimes.on(now, latitude: latitude, longitude: longitude)
        return Snapshot(
            temperatureF: p.temperatureUnit == "C" ? p.temperature * 9 / 5 + 32 : p.temperature,
            condition: p.shortForecast,
            windMph: windMph(p.windSpeed),
            windCardinal: p.windDirection ?? "",
            pressureInHg: pressurePa.map { $0 * 0.0002953 },
            sunrise: sun?.rise,
            sunset: sun?.set
        )
    }

    /// "5 mph" or "5 to 10 mph" -> the higher number.
    static func windMph(_ text: String?) -> Int {
        (text ?? "").split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }.max() ?? 0
    }

    /// Pressure is a bonus: any failure here just leaves it off the card.
    private static func nearestPressure(_ url: URL) async -> Double? {
        guard let stations: Stations = try? await get(url) else { return nil }
        for station in stations.observationStations.prefix(3) {
            if let o: Observation = try? await get(station.appendingPathComponent("observations/latest")),
               let v = o.properties.seaLevelPressure?.value ?? o.properties.barometricPressure?.value {
                return v
            }
        }
        return nil
    }

    private static func get<T: Decodable>(_ url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.timeoutInterval = 10
        request.setValue("WoodlandsFishingGuide (iOS app)", forHTTPHeaderField: "User-Agent")
        request.setValue("application/geo+json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw WeatherError.badResponse }
        return try decoder.decode(T.self, from: data)
    }
}

extension WeatherService.Snapshot {
    /// Forecast wording -> SF Symbol.
    var conditionSymbol: String {
        let c = condition.lowercased()
        if c.contains("thunder") { return "cloud.bolt.rain.fill" }
        if c.contains("snow") || c.contains("flurr") { return "cloud.snow.fill" }
        if c.contains("freez") || c.contains("sleet") || c.contains("ice") { return "cloud.sleet.fill" }
        if c.contains("rain") || c.contains("shower") || c.contains("drizzle") { return "cloud.rain.fill" }
        if c.contains("fog") || c.contains("haze") || c.contains("smoke") { return "cloud.fog.fill" }
        if c.contains("partly") || c.contains("mostly sunny") || c.contains("mostly clear") {
            return isNight ? "cloud.moon.fill" : "cloud.sun.fill"
        }
        if c.contains("cloud") || c.contains("overcast") { return "cloud.fill" }
        return isNight ? "moon.stars.fill" : "sun.max.fill"
    }

    var isNight: Bool {
        guard let sunrise, let sunset else { return false }
        return Date.now < sunrise || Date.now > sunset
    }

    var summary: String {
        "\(Int(temperatureF.rounded())) degrees, \(condition), wind \(windMph) miles per hour \(windCardinal)"
    }
}

/// Sunrise and sunset from the standard NOAA approximation (about a minute off at this latitude).
enum SunTimes {
    static func on(_ date: Date, latitude: Double, longitude: Double, timeZone: TimeZone = .current) -> (rise: Date, set: Date)? {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        let noon = cal.startOfDay(for: date).addingTimeInterval(12 * 3600)
        let rad = Double.pi / 180
        let n = (noon.timeIntervalSince1970 / 86_400 + 2_440_587.5 - 2_451_545.0 + 0.0008).rounded()
        let j = n - longitude / 360
        let m = (357.5291 + 0.98560028 * j).truncatingRemainder(dividingBy: 360)
        let c = 1.9148 * sin(m * rad) + 0.02 * sin(2 * m * rad) + 0.0003 * sin(3 * m * rad)
        let l = (m + c + 180 + 102.9372).truncatingRemainder(dividingBy: 360)
        let transit = 2_451_545.0 + j + 0.0053 * sin(m * rad) - 0.0069 * sin(2 * l * rad)
        let dec = asin(sin(l * rad) * sin(23.44 * rad))
        let cosH = (sin(-0.833 * rad) - sin(latitude * rad) * sin(dec)) / (cos(latitude * rad) * cos(dec))
        guard abs(cosH) <= 1 else { return nil }
        let h = acos(cosH) / rad / 360
        func day(_ jd: Double) -> Date { Date(timeIntervalSince1970: (jd - 2_440_587.5) * 86_400) }
        return (day(transit - h), day(transit + h))
    }
}
