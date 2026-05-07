import Foundation
import CoreLocation

@Observable
final class GeofenceManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    var monitoredRegions: [CLCircularRegion] = []
    var lastEvent: GeofenceEvent? = nil

    struct GeofenceEvent {
        let regionIdentifier: String
        let eventType: String
        let timestamp: Date
    }

    override init() {
        super.init()
        manager.delegate = self
    }

    func startMonitoring(sites: [JobSite]) {
        for region in manager.monitoredRegions {
            manager.stopMonitoring(for: region)
        }
        monitoredRegions.removeAll()

        for site in sites where site.isActive {
            let region = CLCircularRegion(
                center: site.coordinate,
                radius: site.radius,
                identifier: site.id.uuidString
            )
            region.notifyOnEntry = true
            region.notifyOnExit = true
            manager.startMonitoring(for: region)
            monitoredRegions.append(region)
        }
    }

    func stopMonitoringAll() {
        for region in manager.monitoredRegions {
            manager.stopMonitoring(for: region)
        }
        monitoredRegions.removeAll()
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        MainActor.assumeIsolated {
            self.lastEvent = GeofenceEvent(
                regionIdentifier: region.identifier,
                eventType: "enter",
                timestamp: Date()
            )
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        MainActor.assumeIsolated {
            self.lastEvent = GeofenceEvent(
                regionIdentifier: region.identifier,
                eventType: "exit",
                timestamp: Date()
            )
        }
    }
}
