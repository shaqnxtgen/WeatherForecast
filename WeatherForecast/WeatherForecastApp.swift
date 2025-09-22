//
//  WeatherForecastApp.swift
//  WeatherForecast
//
//  Created by Shaquille Nelson on 9/21/25.
//

import SwiftUI

@main
struct WeatherForecastApp: App {
    // App owns the StateObject so it survives view updates
    @StateObject private var viewModel = WeatherViewModel(
        weatherService: OpenMeteoWeatherService() // swap to MockWeatherService() for offline / quick dev
    )
    
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
    }
}
