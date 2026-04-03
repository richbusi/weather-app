import SwiftUI

struct DailyForecastView: View {
    let forecasts: [DailyForecast]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("7日間の予報", systemImage: "calendar")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.8))
                .padding(.horizontal)

            VStack(spacing: 0) {
                ForEach(forecasts) { forecast in
                    HStack {
                        Text(forecast.dayString)
                            .font(.body)
                            .foregroundStyle(.white)
                            .frame(width: 40, alignment: .leading)

                        Text(forecast.dateString)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                            .frame(width: 40)

                        Image(systemName: forecast.iconName)
                            .symbolRenderingMode(.multicolor)
                            .font(.title3)
                            .frame(width: 40)

                        Spacer()

                        HStack(spacing: 4) {
                            Text("\(Int(forecast.minTemperature))°")
                                .foregroundStyle(.white.opacity(0.6))
                                .frame(width: 35, alignment: .trailing)

                            temperatureBar(
                                minTemp: forecast.minTemperature,
                                maxTemp: forecast.maxTemperature
                            )

                            Text("\(Int(forecast.maxTemperature))°")
                                .foregroundStyle(.white)
                                .frame(width: 35, alignment: .leading)
                        }
                        .font(.body)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)

                    if forecast.id != forecasts.last?.id {
                        Divider()
                            .background(.white.opacity(0.2))
                            .padding(.horizontal)
                    }
                }
            }
        }
        .padding(.vertical, 16)
        .background(.ultraThinMaterial.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private func temperatureBar(minTemp: Double, maxTemp: Double) -> some View {
        GeometryReader { geo in
            let totalRange: Double = 40
            let barWidth = geo.size.width
            let minOffset = CGFloat((minTemp + 10) / totalRange) * barWidth
            let maxOffset = CGFloat((maxTemp + 10) / totalRange) * barWidth

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.2))
                    .frame(height: 4)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .green, .yellow, .orange, .red],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(maxOffset - minOffset, 4), height: 4)
                    .offset(x: minOffset)
            }
        }
        .frame(width: 100, height: 4)
    }
}
