import SwiftUI

struct SearchCityView: View {
    @ObservedObject var viewModel: WeatherViewModel
    @Binding var isPresented: Bool
    @State private var searchText = ""

    private var filteredCities: [City] {
        if searchText.isEmpty {
            return WeatherViewModel.defaultCities
        }
        return WeatherViewModel.defaultCities.filter {
            $0.name.contains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredCities) { city in
                Button {
                    Task {
                        await viewModel.fetchWeather(for: city)
                    }
                    isPresented = false
                } label: {
                    HStack {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundStyle(.blue)
                        Text(city.name)
                            .foregroundStyle(.primary)
                        Spacer()
                        if viewModel.cityName == city.name {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "都市を検索")
            .navigationTitle("都市を選択")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") {
                        isPresented = false
                    }
                }
            }
        }
    }
}
