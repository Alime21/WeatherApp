// ContentView.swift

import SwiftUI

struct ContentView: View {
    // Uygulama başladığında Splash'ı göstermek için durum true olmalı.
    @State private var showSplash: Bool = true

    var body: some View {
        // showSplash durumu false olduğunda burası HomeView'e geçer.
        if showSplash {
            // SplashView'e, 3 saniye sonra false yapması için showSplash değişkenini bağlıyoruz.
           SplashView(isActive: $showSplash)
        } else {
            // Splash bitti, ana içeriği gösteriyoruz.
            // HomeView, kendi içinde ViewModel'i oluşturur.
            HomeView()
        }
    }
}

// MARK: - Preview
// Preview'de test etmek için Splash'ı atlayabiliriz
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
