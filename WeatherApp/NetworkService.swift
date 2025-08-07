//
//  NetworkService.swift
//  WeatherApp
//
//  Created by PujaRaj on 07/08/25.
//

import Foundation


struct WeatherService {
    private let apiKey = "6e2ef2ea0538bbf35d0017449d77dcde" 
        
        func getWeather(for city: String) async throws -> WeatherResponse {
            let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
            let urlString =
                "https://api.openweathermap.org/data/2.5/weather?q=\(encodedCity)&appid=\(apiKey)&units=metric"
            print("URL: \(urlString)")
            guard let url = URL(string: urlString) else {
                throw URLError(.badURL)
            }

            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(WeatherResponse.self, from: data)
            return decoded
        }
}
