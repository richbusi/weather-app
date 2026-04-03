import SwiftUI

struct HourlyForecastView: View {
    let forecasts: [HourlyForecast]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("時間ごとの予報", systemImage: "clock")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.8))
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(forecasts) { forecast in
                        VStack(spacing: 8) {
                            Text(forecast.hourString)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))

                            Image(systemName: forecast.iconName)
                                .symbolRenderingMode(.multicolor)
                                .font(.title2)

                            Text("\(Int(forecast.temperature))°")
                                .font(.body)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                        }
                        .frame(width: 60)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 16)
        .background(.ultraThinMaterial.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}
