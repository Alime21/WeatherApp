import Foundation
import CoreLocation

struct UserLocation {
    let latitude: Double
    let longitude: Double
    
    let cityName: String?
    
    let clLocation: CLLocation
    let timestamp: Date
}
