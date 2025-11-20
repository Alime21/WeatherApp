import Foundation

struct DailyForecastResponse: Decodable {
    let list: [ForecastItem]
    let city: CityInfo
}

struct ForecastItem: Decodable {
    let dt: TimeInterval
    let main: MainInfo
    let weather: [Weather]
    let dtTxt: String
}

struct CityInfo: Decodable {
      let name: String            
      let country: String
      
}
