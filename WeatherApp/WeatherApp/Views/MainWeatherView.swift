import SwiftUI

struct MainWeatherView: View {
    @ObservedObject var viewModel: WeatherViewModel

    var body: some View {
        ZStack {
            LinearGradient(
                colors: gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.yellow)
                    Text(error)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        currentWeatherSection
                        detailCardsSection
                        HourlyForecastView(forecasts: viewModel.hourlyForecasts)
                        DailyForecastView(forecasts: viewModel.dailyForecasts)
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Current Weather

    private var currentWeatherSection: some View {
        VStack(spacing: 8) {
            Text(viewModel.cityName)
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(.white)

            Image(systemName: viewModel.weatherIcon)
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 80))
                .shadow(radius: 5)

            Text("\(Int(viewModel.currentTemperature))°")
                .font(.system(size: 76, weight: .thin))
                .foregroundStyle(.white)

            Text(viewModel.weatherDescription)
                .font(.title3)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(.top, 20)
    }

    // MARK: - Detail Cards

    private var detailCardsSection: some View {
        HStack(spacing: 16) {
            DetailCard(
                icon: "wind",
                title: "風速",
                value: String(format: "%.1f km/h", viewModel.currentWindSpeed)
            )
            DetailCard(
                icon: "humidity.fill",
                title: "湿度",
                value: "\(viewModel.currentHumidity)%"
            )
        }
        .padding(.horizontal)
    }

    // MARK: - Gradient

    private var gradientColors: [Color] {
        switch viewModel.currentWeatherCode {
        case 0, 1:
            return [Color(red: 0.1, green: 0.5, blue: 0.9), Color(red: 0.3, green: 0.7, blue: 1.0)]
        case 2, 3:
            return [Color(red: 0.4, green: 0.5, blue: 0.6), Color(red: 0.6, green: 0.7, blue: 0.8)]
        case 61, 63, 65, 80, 81, 82:
            return [Color(red: 0.3, green: 0.4, blue: 0.5), Color(red: 0.4, green: 0.5, blue: 0.6)]
        case 71, 73, 75, 85, 86:
            return [Color(red: 0.7, green: 0.8, blue: 0.9), Color(red: 0.8, green: 0.9, blue: 1.0)]
        default:
            return [Color(red: 0.2, green: 0.4, blue: 0.7), Color(red: 0.4, green: 0.6, blue: 0.9)]
        }
    }
}

// MARK: - Detail Card

struct DetailCard: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.white)
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
