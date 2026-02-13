import Foundation
import CoreLocation
import Contacts

class LocationService: NSObject, ObservableObject {
    @Published var hasArrivedAtLocation: Bool = false
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let locationManager = CLLocationManager()
    private var currentGeofence: CLCircularRegion?

    override init() {
        super.init()
        locationManager.delegate = self
        authorizationStatus = locationManager.authorizationStatus
    }

    // Request location permission
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    // Setup geofencing for event location
    func setupGeofence(for location: String) async {
        // Clear existing geofence
        clearGeofence()

        // Geocode the location string
        let geocoder = CLGeocoder()

        do {
            let placemarks = try await geocoder.geocodeAddressString(location)

            guard let placemark = placemarks.first,
                  let coordinate = placemark.location?.coordinate else {
                print("Could not geocode location: \(location)")
                return
            }

            await MainActor.run {
                self.createGeofence(at: coordinate, identifier: location)
            }
        } catch {
            print("Geocoding error: \(error)")
        }
    }

    // Create circular geofence
    private func createGeofence(at coordinate: CLLocationCoordinate2D, identifier: String) {
        let region = CLCircularRegion(
            center: coordinate,
            radius: 100, // 100 meters
            identifier: identifier
        )

        region.notifyOnEntry = true
        region.notifyOnExit = false

        currentGeofence = region
        locationManager.startMonitoring(for: region)

        print("Started monitoring geofence for: \(identifier)")
    }

    // Clear current geofence
    func clearGeofence() {
        if let geofence = currentGeofence {
            locationManager.stopMonitoring(for: geofence)
            currentGeofence = nil
        }

        hasArrivedAtLocation = false
    }

    // Reset arrival status
    func resetArrivalStatus() {
        hasArrivedAtLocation = false
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationService: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        if region.identifier == currentGeofence?.identifier {
            DispatchQueue.main.async {
                self.hasArrivedAtLocation = true
                print("Entered geofence region: \(region.identifier)")
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        if region.identifier == currentGeofence?.identifier {
            DispatchQueue.main.async {
                self.hasArrivedAtLocation = false
                print("Exited geofence region: \(region.identifier)")
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?, withError error: Error) {
        print("Monitoring failed for region: \(region?.identifier ?? "unknown"), error: \(error)")
    }
}
