// HomeView.swift
import Combine
import SwiftUI
import Foundation

struct HomeView: View {
    
    // ViewModel'i oluşturuyoruz. Bu sayede HomeView açılır açılmaz
    // ViewModel'in init() metodu çalışır ve veri çekme işlemi başlar.
    @StateObject var viewModel = HomeViewModel()
    
    var body: some View {
        ZStack {
            // Arka Plan Rengi
            Color(red: 0.9, green: 0.95, blue: 1.0) // Açık Mavi/Beyaz ton
                .ignoresSafeArea()
            
            VStack {
                // MARK: - Yüklenme ve Hata Durumları
                if viewModel.isLoading {
                    ProgressView("Hava Durumu Yükleniyor...")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .padding(.top, 100)
                    
                } else if let errorMessage = viewModel.errorMessage {
                    // Hata mesajı varsa göster
                    Text("HATA: \(errorMessage)")
                        .foregroundColor(.red)
                        .padding()
                        .multilineTextAlignment(.center)
                    
                } else if let data = viewModel.currentWeatherData {
                    // MARK: - Veri Geldiğinde Ana İçerik
                    
                    // Örn. Şehir Adı
                    Text(data.cityName)
                        .font(.largeTitle)
                        .fontWeight(.light)
                        .padding(.bottom, 2)
                    
                    // Örn. Sıcaklık ve Simge
                    HStack(spacing: 15) {
                        Image(systemName: data.iconName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                            .foregroundColor(.orange)
                        
                        Text("\(data.temperature)°C")
                            .font(.system(size: 80, weight: .thin))
                    }
                    
                    // Örn. Koşul Açıklaması
                    Text(data.conditionDescription)
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    
                    // MARK: - Günlük Tahmin Listesi (Basit Gösterim)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(viewModel.dailyForecastData.prefix(8), id: \.id) { forecast in
                                // Normalde burası DailyForecastItemView olurdu
                                VStack {
                                    Text(forecast.time)
                                        .font(.caption) // Zamanı gösteren fonksiyon (aşağıda)
                                        .font(.caption)
                                    Text("\(forecast.temperature)°")
                                        .font(.title2)
                                }
                                .padding(10)
                                .background(Color.white.opacity(0.8))
                                .cornerRadius(10)
                                .shadow(radius: 1)
                            }
                        }
                        .padding()
                    }
                    .frame(height: 150)
                    
                    Spacer() // Ekranın üst kısmında kalması için
                    
                } else {
                    // Hiç veri yoksa ve hata da yoksa (çok nadir)
                    Text("Veri bekleniyor...")
                }
            }
        }
    }
    
    // Unix Time'ı saat formatına dönüştüren basit bir helper fonksiyon
    private func getTime(from unixTime: TimeInterval) -> String {
        let date = Date(timeIntervalSince1970: unixTime)
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
