import Foundation
import EventKit
import CoreLocation

class PermissionManager: ObservableObject {
    @Published var calendarStatus: EKAuthorizationStatus = .notDetermined
    @Published var locationStatus: CLAuthorizationStatus = .notDetermined

    var isReady: Bool {
        let calendarGranted = calendarStatus == .authorized || calendarStatus == .fullAccess
        let locationGranted = locationStatus == .authorizedWhenInUse || locationStatus == .authorizedAlways
        return calendarGranted && locationGranted
    }

    var calendarStatusMessage: String {
        switch calendarStatus {
        case .notDetermined:
            return "Not requested"
        case .authorized, .fullAccess:
            return "Granted"
        case .denied:
            return "Denied"
        case .restricted:
            return "Restricted"
        case .writeOnly:
            return "Write only"
        @unknown default:
            return "Unknown"
        }
    }

    var locationStatusMessage: String {
        switch locationStatus {
        case .notDetermined:
            return "Not requested"
        case .authorizedWhenInUse, .authorizedAlways:
            return "Granted"
        case .denied:
            return "Denied"
        case .restricted:
            return "Restricted"
        @unknown default:
            return "Unknown"
        }
    }

    func updateCalendarStatus(_ status: EKAuthorizationStatus) {
        calendarStatus = status
    }

    func updateLocationStatus(_ status: CLAuthorizationStatus) {
        locationStatus = status
    }

    func openSettings() {
        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
            if UIApplication.shared.canOpenURL(settingsUrl) {
                UIApplication.shared.open(settingsUrl)
            }
        }
    }
}
