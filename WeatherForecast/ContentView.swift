//
//  ContentView.swift
//  WeatherForecast
//
//  Created by Shaquille Nelson on 9/21/25.
//

import SwiftUI

struct ContentView: View {
    // The App owns the StateObject; child views observe it
    @ObservedObject var viewModel: WeatherViewModel
    @State private var searchText = ""

    var body: some View {
        VStack(spacing: 16) {
            // Search bar
            HStack {
                TextField("Enter city...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
                Button("Search") {
                    viewModel.searchCity(searchText)
                }
                .padding(.trailing)
            }
            
            // Show Results
            if !viewModel.searchResults.isEmpty {
                List(viewModel.searchResults, id: \.name) { location in
                    Button(action: {
                        viewModel.setLocation(latitude: location.latitude, longitude: location.longitude)
                        viewModel.loadWeather()
                        searchText = ""
                        viewModel.searchResults = []
                    }) {
                        Text(location.name)
                    }
                }
                .frame(height: 200)
            }
            
            HStack {
                Text("Weather Forecast")
                    .font(.title2)
                    .bold()
                Spacer()
                Button(action: { viewModel.loadWeather() }) {
                    Image(systemName: "arrow.clockwise")
                }
                .help("Reload")
            }
            .padding(.horizontal)

            if viewModel.isLoading {
                ProgressView("Loading weather...").padding()
            } else if let forecasts = viewModel.forecasts {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(forecasts) { forecast in
                            DayForecast(
                                day: forecast.day,
                                isRainy: forecast.isRainy,
                                high: forecast.high,
                                low: forecast.low
                            )
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                        }
                    }
                    .padding(.horizontal)
                }
            } else if let error = viewModel.errorMessage {
                Text("Error: \(error)").foregroundColor(.red).padding()
            } else {
                Text("No data yet").foregroundStyle(Color.secondary)
            }
        }
        .onAppear { viewModel.loadWeather() }
    }
}

// Preview uses the Mock service (no network in preview)
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(viewModel: WeatherViewModel(weatherService: MockWeatherService()))
    }
}

struct DayForecast: View {
    let day: String
    let isRainy: Bool
    let high: Int
    let low: Int

    var iconName: String { isRainy ? "cloud.rain.fill" : "sun.max.fill" }
    var iconColor: Color { isRainy ? Color.blue : Color.yellow }

    var body: some View {
        VStack {
            Text(day).font(.headline)
            Image(systemName: iconName)
                .foregroundStyle(iconColor)
                .font(.largeTitle)
                .padding(5)
            Text("High: \(high)").fontWeight(.semibold)
            Text("Low: \(low)")
                .fontWeight(.medium)
                .foregroundStyle(Color.secondary)
        }
        .padding()
    }
}
