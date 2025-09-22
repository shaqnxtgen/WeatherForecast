//
//  OpenMeteoWeatherService.swift
//  WeatherForecast
//
//  Created by Shaquille Nelson on 9/22/25.
//

import Foundation

struct OpenMeteoWeatherService: WeatherService {
    func fetchForecasts(latitude: Double, longitude: Double) async throws -> [Forecast] {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            .init(name: "latitude", value: "\(latitude)"),
            .init(name: "longitude", value: "\(longitude)"),
            .init(name: "daily", value: "temperature_2m_max,temperature_2m_min,precipitation_sum"),
            .init(name: "timezone", value: "auto")
        ]
        let url = components.url!

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        let decoded = try decoder.decode(OpenMeteoResponse.self, from: data)
        return decoded.toForecasts()
    }
}

private struct OpenMeteoResponse: Codable {
    let daily: Daily

    struct Daily: Codable {
        let time: [String]
        let temperature_2m_max: [Double]
        let temperature_2m_min: [Double]
        let precipitation_sum: [Double]
    }

    func toForecasts() -> [Forecast] {
        let count = min(daily.time.count,
                        daily.temperature_2m_max.count,
                        daily.temperature_2m_min.count,
                        daily.precipitation_sum.count)

        var results: [Forecast] = []
        let isoFormatter = DateFormatter()
        isoFormatter.dateFormat = "yyyy-MM-dd"
        let weekdayFormatter = DateFormatter()
        weekdayFormatter.dateFormat = "E" // Mon, Tue

        for i in 0..<count {
            let raw = daily.time[i]
            let dayName: String
            if let date = isoFormatter.date(from: raw) {
                dayName = weekdayFormatter.string(from: date)
            } else {
                dayName = raw
            }

            let precip = daily.precipitation_sum[i]
            let isRainy = precip > 0.1 // small threshold
            let high = Int(daily.temperature_2m_max[i].rounded())
            let low = Int(daily.temperature_2m_min[i].rounded())

            results.append(Forecast(day: dayName, isRainy: isRainy, high: high, low: low))
        }
        return results
    }
}
