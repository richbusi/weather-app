import Foundation
import SwiftUI

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var currentTemperature: Double = 0
    @Published var currentWeatherCode: Int = 0
    @Published var currentWindSpeed: Double = 0
    @Published var currentHumidity: Int = 0
    @Published var hourlyForecasts: [HourlyForecast] = []
    @Published var dailyForecasts: [DailyForecast] = []
    @Published var cityName: String = "東京"
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = WeatherService.shared

    static let defaultCities: [City] = [
        City(name: "東京", latitude: 35.6762, longitude: 139.6503),
        City(name: "大阪", latitude: 34.6937, longitude: 135.5023),
        City(name: "名古屋", latitude: 35.1815, longitude: 136.9066),
        City(name: "札幌", latitude: 43.0618, longitude: 141.3545),
        City(name: "福岡", latitude: 33.5904, longitude: 130.4017),
        City(name: "仙台", latitude: 38.2682, longitude: 140.8694),
        City(name: "広島", latitude: 34.3853, longitude: 132.4553),
        City(name: "京都", latitude: 35.0116, longitude: 135.7681),
        City(name: "神戸", latitude: 34.6901, longitude: 135.1956),
        City(name: "那覇", latitude: 26.2124, longitude: 127.6809),
    ]

    var weatherDescription: String {
        WeatherCode.description(for: currentWeatherCode)
    }

    var weatherIcon: String {
        WeatherCode.icon(for: currentWeatherCode)
    }

    func fetchWeather(for city: City) async {
        isLoading = true
        errorMessage = nil
        cityName = city.name

        do {
            let response = try await service.fetchWeather(
                latitude: city.latitude,
                longitude: city.longitude
            )

            currentTemperature = response.currentWeather.temperature
            currentWeatherCode = response.currentWeather.weathercode
            currentWindSpeed = response.currentWeather.windspeed
            hourlyForecasts = service.parseHourlyForecasts(from: response.hourly)
            dailyForecasts = service.parseDailyForecasts(from: response.daily)

            if let firstHumidityIndex = response.hourly.time.firstIndex(where: { time in
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
                guard let date = formatter.date(from: time) else { return false }
                return date >= Date()
            }) {
                currentHumidity = response.hourly.relativehumidity2m[firstHumidityIndex]
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func fetchWeather(latitude: Double, longitude: Double) async {
        isLoading = true
        errorMessage = nil
        cityName = "現在地"

        do {
            let response = try await service.fetchWeather(
                latitude: latitude,
                longitude: longitude
            )

            currentTemperature = response.currentWeather.temperature
            currentWeatherCode = response.currentWeather.weathercode
            currentWindSpeed = response.currentWeather.windspeed
            hourlyForecasts = service.parseHourlyForecasts(from: response.hourly)
            dailyForecasts = service.parseDailyForecasts(from: response.daily)

            if let firstHumidityIndex = response.hourly.time.firstIndex(where: { time in
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
                guard let date = formatter.date(from: time) else { return false }
                return date >= Date()
            }) {
                currentHumidity = response.hourly.relativehumidity2m[firstHumidityIndex]
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
