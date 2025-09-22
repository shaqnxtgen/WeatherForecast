//
//  WeatherViewModel.swift
//  WeatherForecast
//
//  Created by Shaquille Nelson on 9/22/25.
//

import Foundation

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var forecasts: [Forecast]? = nil
    @Published var isLoading = false
    @Published var errorMessage: String? = nil

    private let weatherService: WeatherService
    private(set) var latitude: Double
    private(set) var longitude: Double
    private let geocodingService: GeocodingService?

    init(weatherService: WeatherService, geocodingService: GeocodingService? = nil, latitude: Double = 40.71, longitude: Double = -74.01) {
        self.weatherService = weatherService
        self.geocodingService = geocodingService
        self.latitude = latitude
        self.longitude = longitude
    }
    
    @Published var searchResults: [Location] = []
    
    func searchCity(_ query: String) {
            Task {
                guard let geocodingService else { return }
                do {
                    searchResults = try await geocodingService.searchCity(query)
                } catch {
                    searchResults = []
                    errorMessage = "Search failed: \(error.localizedDescription)"
                }
            }
        }


    func loadWeather() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                let result = try await weatherService.fetchForecasts(latitude: latitude, longitude: longitude)
                self.forecasts = result
            } catch {
                self.errorMessage = error.localizedDescription
                self.forecasts = nil
            }
            isLoading = false
        }
    }

    /// Optional: change coordinates and refresh
    func setLocation(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
        loadWeather()
    }
}
