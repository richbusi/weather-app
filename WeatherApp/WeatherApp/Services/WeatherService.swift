import Foundation

class WeatherService {
    static let shared = WeatherService()

    private init() {}

    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&current_weather=true&hourly=temperature_2m,weathercode,relativehumidity_2m&daily=weathercode,temperature_2m_max,temperature_2m_min&timezone=Asia%2FTokyo&forecast_days=7"

        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw WeatherError.serverError
        }

        let decoder = JSONDecoder()
        return try decoder.decode(WeatherResponse.self, from: data)
    }

    func parseHourlyForecasts(from hourly: HourlyWeather) -> [HourlyForecast] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        formatter.timeZone = TimeZone(identifier: "Asia/Tokyo")

        let now = Date()
        var forecasts: [HourlyForecast] = []

        for i in 0..<min(hourly.time.count, hourly.temperature2m.count) {
            guard let date = formatter.date(from: hourly.time[i]) else { continue }
            if date >= now && forecasts.count < 24 {
                forecasts.append(HourlyForecast(
                    time: date,
                    temperature: hourly.temperature2m[i],
                    weatherCode: i < hourly.weathercode.count ? hourly.weathercode[i] : 0
                ))
            }
        }

        return forecasts
    }

    func parseDailyForecasts(from daily: DailyWeather) -> [DailyForecast] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "Asia/Tokyo")

        var forecasts: [DailyForecast] = []

        for i in 0..<daily.time.count {
            guard let date = formatter.date(from: daily.time[i]) else { continue }
            forecasts.append(DailyForecast(
                date: date,
                weatherCode: daily.weathercode[i],
                maxTemperature: daily.temperature2mMax[i],
                minTemperature: daily.temperature2mMin[i]
            ))
        }

        return forecasts
    }
}

enum WeatherError: LocalizedError {
    case invalidURL
    case serverError
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "無効なURLです"
        case .serverError: return "サーバーエラーが発生しました"
        case .decodingError: return "データの解析に失敗しました"
        }
    }
}
