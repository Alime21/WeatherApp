import Foundation
import Combine
import CoreLocation

struct DailyForecastDisplayData: Identifiable {
    let id = UUID()
    let time: String
    let temperature: Int
    let iconName: String
}

// MARK: - Processed Models (UI'a Özel Basitleştirilmiş Veri Modeli)
// Bu model, View'in ihtiyacı olan sadeleştirilmiş veriyi içerir.
struct CurrentWeatherDisplayData: Identifiable{
    let id = UUID()
    let cityName: String
    let temperature: Int
    let conditionDescription: String
    let iconName: String
}

// MARK: - HomeViewModel
final class HomeViewModel: ObservableObject {
    
    // MARK: - @Published Properties (View'a güncelleme gönderir)
    @Published var currentWeatherData: CurrentWeatherDisplayData?
    @Published var dailyForecastData: [DailyForecastDisplayData] = []
    @Published var isLoading: Bool = true
    @Published var errorMessage: String?
    
    // MARK: - Services & Subscriptions
    private let weatherService = WeatherService()
    // LocationManagerı @StateObject gibi başlatıyoruz
    private let locationManager = LocationManager()
    // Combine aboneliklerini yönetmek için
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: -Initialization
   init() {
        locationManager.startUpdatingLocation()
        
        // Konum Servisini dinle: Konum her değiştiğinde veya ilk geldiğinde tetiklenir.
        locationManager.$userLocation
            .compactMap { $0?.clLocation } // Sadece CLLocation değeri varsa devam et
            .sink { [weak self] (location: CLLocation) in
                guard let self = self else { return }
                
                // Konum bilgisini aldık, şimdi API çağrılarını başlat.
                let latitude = location.coordinate.latitude
                let longitude = location.coordinate.longitude
                
                // Aynı anda hem anlık hem de tahmin verilerini çek
                self.fetchWeather(latitude: latitude, longitude: longitude)
                
            }
            .store(in: &cancellables)
    }

    
    // MARK: - Data Fetching Logic
    func fetchWeather(latitude: Double, longitude: Double){
        //yeni bir çağrı başladığında View a yükleniyor bilgisini gönder
        self.isLoading = true
        self.errorMessage = nil
        
        // İşlemleri arka planda asenkron olarak yürütmek için Task kullanıyoruz
        Task {
            do {
                // 1.anlık hava durumunu çek
                let currentResponse = try await weatherService.fetchCurrentWeather(
                    latitude: latitude,
                    longitude: longitude
                )
                // 2.tahmin verilerini çek
                let dailyForecastResponse = try await weatherService.fetchDailyForecast(
                    latitude: latitude,
                    longitude: longitude
                )
                // UI Güncellemesi (MainActor de yapılmalı)
                await MainActor.run {
                    // veriyi View için basit bir modele dönüştür(mapping)
                    self.currentWeatherData = self.mapCurrentWeather(response: currentResponse)
                    self.dailyForecastData = dailyForecastResponse.list as? [DailyForecastDisplayData] ?? []
                    
                    self.isLoading = false
                }
            } catch {
                print("heyo")
                // hata yakalama ve view a gönderme
                await MainActor.run {
                    self.isLoading = false
                    self.errorMessage = self.handle(error: error)
                }
            }
        }
    }
    
    // MARK: - Data Mapping and Error Handling
    // API' den gelen karmaşık veriyi View'in kolayca kullanacağı hale dönüştürür.
    private func mapCurrentWeather(response: WeatherResponse) -> CurrentWeatherDisplayData? {
        let temperature = Int(response.main.temp.rounded())
        let conditionDescription = response.weather.first?.description ?? "Unknown"
        // Hava koşuluna göre bir SF Symbol adı belirleme mantığı (Örnek)
        let icon: String = {
            switch response.weather.first?.main {
            case "Clear": return "sun.max.fill"
            case "Rain": return "cloud.rain.fill"
            case "Clouds": return "cloud.fill"
            default: return "questionmark.circle"
            }}()
        
        return CurrentWeatherDisplayData(
            cityName: response.name,
            temperature: temperature,
            conditionDescription: conditionDescription.capitalized,
            iconName: icon
        )
    }
    
    private func handle(error: Error) -> String {
        // Hata türlerine göre kullanıcı dostu mesajlar oluşturur
        if let networkError = error as? NetworkError {
            switch networkError {
            case .invalidURL:
                return "Invalid API address."
            case .invalidResponse:
                return "Incorrect response received from API."
            case .decodingFailed(_):
                return "Data reading error. (Model mismatch)"
            case .apiError(let msg):
                return "API hatası: \(msg)"
            }
        }
        return "Bilinmeyen bir hata oluştu."
    }
}
