//
//  GeocodingService.swift
//  WeatherForecast
//
//  Created by Shaquille Nelson on 9/22/25.
//

import Foundation

struct Location {
    let name: String
    let latitude: Double
    let longitude: Double
}

protocol GeocodingService {
    func searchCity(_ query: String) async throws -> [Location]
}

struct NominatimGeocodingService: GeocodingService {
    func searchCity(_ query: String) async throws -> [Location] {
        var components = URLComponents(string: "https://nominatim.openstreetmap.org/search")!
        components.queryItems = [
            .init(name: "q", value: query),
            .init(name: "format", value: "json"),
            .init(name: "limit", value: "5")
        ]
        let url = components.url!

        var request = URLRequest(url: url)
        request.setValue("WeatherForecastApp", forHTTPHeaderField: "User-Agent")

        let (data, _) = try await URLSession.shared.data(for: request)
        let decoded = try JSONDecoder().decode([NominatimResponse].self, from: data)

        return decoded.compactMap { item in
            if let lat = Double(item.lat), let lon = Double(item.lon) {
                return Location(name: item.display_name, latitude: lat, longitude: lon)
            }
            return nil
        }
    }

    private struct NominatimResponse: Codable {
        let display_name: String
        let lat: String
        let lon: String
    }
}
