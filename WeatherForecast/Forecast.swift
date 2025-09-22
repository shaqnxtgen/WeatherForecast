//
//  Forecast.swift
//  WeatherForecast
//
//  Created by Shaquille Nelson on 9/22/25.
//

import Foundation

struct Forecast: Identifiable {
    let id = UUID()
    let day: String        // "Mon", "Tue", or a date string
    let isRainy: Bool
    let high: Int
    let low: Int
}
