


import UIKit
import Foundation

final class WeatherViewModel {
    
    // MARK: - Properties
    
    var city: String = ""
    
    var onWeatherUpdate: ((WeatherResponse) -> Void)?
    var onError: ((String) -> Void)?
    
    private let service = WeatherService()
    
    // MARK: - Fetch Weather
    
    func fetchWeather() async {
        guard !city.trimmingCharacters(in: .whitespaces).isEmpty else {
            onError?("Please enter a city name.")
            return
        }
        
        do {
            let weather = try await service.getWeather(for: city)
            onWeatherUpdate?(weather)
        } catch {
            onError?("Could not fetch weather. Please try again.")
        }
    }
}
