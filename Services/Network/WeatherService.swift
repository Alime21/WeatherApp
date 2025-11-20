import Foundation
// MARK: - Types of error
enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case decodingFailed(Error)
    case apiError(String)
}
// MARK: - WeatherService
final class WeatherService {
    
    // 1A. (for CurrentWeather) validation main function (asynchronous/pend) asynchronous) from API
    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        let urlString = "\(APIConstants.baseURL)weather?lat=\(latitude)&lon=\(longitude)&appid=\(APIConstants.apiKey)&units=metric&lang=tr"
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }
        do {
            // 2. HTTP request
            let (data, response) = try await URLSession.shared.data(from: url)
            
            // 3. check the result
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw NetworkError.invalidResponse
            }
            
            // 4.Decoding
            let decoder = JSONDecoder()
            //Convert snake_case (underscore) names in JSON to camelCase in Swift
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            // convert data from the API into your predefined WeatherResponse model
            let decodedResponse = try decoder.decode(WeatherResponse.self, from: data)
            
            return decodedResponse
            
        } catch let decodingError as DecodingError {
            // catch the Decoding error
            throw NetworkError.decodingFailed(decodingError)
        } catch {
            // catch the other errors
            throw error
        }
    }
    
    // 1B. (for DailyForecast)
    func fetchDailyForecast(latitude: Double, longitude: Double) async throws -> DailyForecastResponse {
        let urlString = "\(APIConstants.baseURL)forecast?lat=\(latitude)&lon=\(longitude)&appid=\(APIConstants.apiKey)&units=metric&lang=tr"
        
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }
        
        do {
            // 2.
            let (data, response) = try await URLSession.shared.data(from: url)
            // 3.
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw NetworkError.invalidResponse
            }
            // 4. decoder
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let decodedResponse = try decoder.decode(DailyForecastResponse.self, from: data)
            
            return decodedResponse
            
        } catch let decodingError as DecodingError {
            throw NetworkError.decodingFailed(decodingError)
        } catch {
            throw error
        }
    }
}
