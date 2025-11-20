import Foundation

// MARK: - Main struct of API response (Model returned by WeatherService)
struct WeatherResponse: Decodable {
    let name: String
    let main: MainInfo
    let weather: [Weather]
    let wind: WindInfo
}

struct MainInfo: Decodable {
    let temp: Double
    let humidity: Int
    let pressure: Int
    
    let feelsLike: Double
}

struct Weather: Decodable {
    let description: String
    let main: String
    let icon: String
}

struct WindInfo: Decodable {
    let speed: Double
}
