import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @StateObject private var locationService = LocationService()
    @State private var showCitySearch = false

    var body: some View {
        NavigationStack {
            MainWeatherView(viewModel: viewModel)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            locationService.requestPermission()
                            locationService.requestLocation()
                        } label: {
                            Image(systemName: "location.fill")
                                .foregroundStyle(.white)
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showCitySearch = true
                        } label: {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(.white)
                        }
                    }
                }
                .sheet(isPresented: $showCitySearch) {
                    SearchCityView(viewModel: viewModel, isPresented: $showCitySearch)
                }
        }
        .task {
            await viewModel.fetchWeather(for: WeatherViewModel.defaultCities[0])
        }
        .onChange(of: locationService.currentLocation) { _, newLocation in
            if let location = newLocation {
                Task {
                    await viewModel.fetchWeather(
                        latitude: location.coordinate.latitude,
                        longitude: location.coordinate.longitude
                    )
                }
            }
        }
    }
}
