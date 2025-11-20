import Foundation
import CoreLocation   // for location service
import Combine        // to send data to SwiftUI with ObservableObject

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    
    // Core Location engine
    private let manager = CLLocationManager()
    
    // broadcasts the last known location, to be used in the UI
    @Published var userLocation: UserLocation?
    
    // broadcasts the current authorization status to the UI
    @Published var authorizationStatus: CLAuthorizationStatus?
    
    override init() {
        super.init()
        // assign delegate to this class
        manager.delegate = self
        //determine how precise(hassas)the location should be
        manager.desiredAccuracy = kCLLocationAccuracyReduced
        //ask for permission if the app is in use
        manager.requestWhenInUseAuthorization()
    }
    
    // function to start updating location
    func startUpdatingLocation() {
        // start updating the location if permission is granted
        if authorizationStatus == .authorizedWhenInUse {
            manager.startUpdatingLocation()
        }
    }
    
    // MARK: - CLLocationManagerDelegate Methods
    // called when the location is updated
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        // update the UI by updating the @Published location
        self.userLocation = userLocation
        manager.stopUpdatingLocation()
    }
    // called when the authorization(izin) status changes
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        self.authorizationStatus = status
        
        if status == .authorizedWhenInUse {
            startUpdatingLocation()
        }
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
}
