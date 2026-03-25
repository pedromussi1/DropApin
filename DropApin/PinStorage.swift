import Foundation
import CoreLocation

class PinStorage: ObservableObject {

    private let latKey = "dropapin_latitude"
    private let lonKey = "dropapin_longitude"

    @Published var savedPin: CLLocationCoordinate2D?

    init() {
        let lat = UserDefaults.standard.double(forKey: latKey)
        let lon = UserDefaults.standard.double(forKey: lonKey)
        // UserDefaults returns 0.0 when a key doesn't exist.
        // (0, 0) is in the Gulf of Guinea — safe sentinel for "no pin saved".
        if lat != 0.0 || lon != 0.0 {
            savedPin = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
    }

    func savePin(at coordinate: CLLocationCoordinate2D) {
        savedPin = coordinate
        UserDefaults.standard.set(coordinate.latitude, forKey: latKey)
        UserDefaults.standard.set(coordinate.longitude, forKey: lonKey)
    }

    func clearPin() {
        savedPin = nil
        UserDefaults.standard.removeObject(forKey: latKey)
        UserDefaults.standard.removeObject(forKey: lonKey)
    }
}
