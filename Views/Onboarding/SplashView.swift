import SwiftUI
import SceneKit

struct SplashView: View {
    @Binding var isActive: Bool
    @State private var rotationAngle: Angle = .zero
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()   //background
            
            // Buraya dönen dünya görseli ve "WeatherApp" metni gelecek
            VStack(spacing: 30) {
                // Image(systemName: "earth") yerine kendi görselimiz
                Image("earth")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250)
                    .foregroundColor(Color(red: 0.1, green: 0.4, blue: 0.8))
                    .shadow(color: .blue, radius: 15)
                // Dönüş efektini uyguluyoruz
                    .rotation3DEffect(rotationAngle,
                                      axis: (x: 0.0, y: 1.0, z: 0.0))
                Text("WeatherApp")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
            }
        }
        .onAppear {
            startGlobeRotationAnimation()
        }
    }
    // MARK: - Animation
    private func startGlobeRotationAnimation() {
        // Animasyonu doğrusal (linear) olarak 2 saniyede bir tur dönecek şekilde
        // ve sonsuz tekrar edecek şekilde ayarlıyoruz.
        withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
            rotationAngle = .degrees(360) // Tam bir tur
        }
        // SplashView ekrana gelir gelmez animasyonu ve zamanlayıcıyı başlat
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            // 3 saniye sonra isActive'ı false yaparak ContentView'e geçişi bildir
            self.isActive = false
        }
    }
}


/* import SwiftUI
import SceneKit // SceneKit kütüphanesini import ediyoruz

/**
 SwiftUI ortamına bir SceneKit View'i (SCNView) entegre etmek için kullanılır.
 Bu, gerçek 3D uzayda dönen bir küre oluşturur.
*/
struct SceneKitGlobe: UIViewRepresentable {
    
    // UIViewRepresentable protokolü gereği zorunlu metot.
    // SceneKit View'i oluşturur ve sahnemizi ayarlar.
    func makeUIView(context: Context) -> SCNView {
        
        let sceneView = SCNView()
        sceneView.autoenablesDefaultLighting = true // Otomatik ışıklandırmayı aç
        sceneView.allowsCameraControl = false // Kullanıcının kamerayı kontrol etmesini engelle (Splash için önemli)
        sceneView.backgroundColor = .black // Arka plan siyah
        
        // MARK: - 3D SAHNE AYARLARI
        let scene = SCNScene()
        sceneView.scene = scene
        
        // MARK: - KÜRE OLUŞTURMA (DÜNYA)
        // Küre geometrisi oluşturuyoruz
        let sphere = SCNSphere(radius: 1.5) // Kürenin yarıçapı
        
        // Küreye malzeme (görünüm) uyguluyoruz
        let material = SCNMaterial()
        // DİKKAT: Gerçekçi görünüm için bir Dünya haritası (Texture) gerekir, ancak
        // harici dosyalar (Asset Catalog) kullanılamadığı için şimdilik düz mavi renkte kalacaktır.
        material.diffuse.contents = UIColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1.0)
        sphere.materials = [material]
        
        // Küre geometrisini bir düğüme (Node) bağlıyoruz
        let sphereNode = SCNNode(geometry: sphere)
        sphereNode.position = SCNVector3(x: 0, y: 0, z: 0) // Sahnenin merkezine yerleştir
        scene.rootNode.addChildNode(sphereNode)
        
        // MARK: - IŞIKLANDIRMA
        // Kürenin aydınlatılması için Omnidireksiyonel ışık ekliyoruz
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.type = .omni
        lightNode.position = SCNVector3(x: 0, y: 10, z: 10)
        scene.rootNode.addChildNode(lightNode)
        
        // MARK: - KAMERA
        // Kamerayı kürenin önüne yerleştiriyoruz
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        // Küreyi görebilmek için kamerayı geriye çekiyoruz (Z ekseni)
        cameraNode.position = SCNVector3(x: 0, y: 0, z: 5)
        scene.rootNode.addChildNode(cameraNode)
        
        // MARK: - DÖNÜŞ ANİMASYONU
        // Kürenin kendi Y ekseni (yukarı-aşağı) etrafında dönmesini sağlar.
        let rotationAction = SCNAction.repeatForever(
            SCNAction.rotateBy(
                x: 0,
                y: CGFloat(2 * Double.pi), // Tam bir tur (360 derece)
                z: 0,
                duration: 8.0 // Bir tur 8 saniye sürsün
            )
        )
        sphereNode.runAction(rotationAction)
        
        return sceneView
    }
    
    // UIViewRepresentable protokolü gereği zorunlu metot (Güncelleme işlemi yapılmayacak)
    func updateUIView(_ uiView: SCNView, context: Context) {}
}
*/
