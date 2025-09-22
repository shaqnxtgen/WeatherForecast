//
//  WeatherService.swift
//  WeatherForecast
//
//  Created by Shaquille Nelson on 9/22/25.
//

import Foundation

protocol WeatherService {
    /// Fetch daily forecasts for the given latitude/longitude.
    func fetchForecasts(latitude: Double, longitude: Double) async throws -> [Forecast]
}

// Simple mock for previews and offline dev
struct MockWeatherService: WeatherService {
    func fetchForecasts(latitude: Double, longitude: Double) async throws -> [Forecast] {
        // Simulate network latency
        try await Task.sleep(nanoseconds: 300_000_000)
        return [
            Forecast(day: "Mon", isRainy: false, high: 70, low: 50),
            Forecast(day: "Tue", isRainy: true, high: 60, low: 45),
            Forecast(day: "Wed", isRainy: false, high: 75, low: 55),
        ]
    }
}
