import Foundation
import CoreLocation

func haversine(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
    let earthRadius = 6371000.0

    let latDelta = to.latitude.radians - from.latitude.radians
    let lonDelta = to.longitude.radians - from.longitude.radians

    let a = sin(latDelta / 2) * sin(latDelta / 2) +
            cos(from.latitude.radians) * cos(to.latitude.radians) *
            sin(lonDelta / 2) * sin(lonDelta / 2)

    let c = 2 * atan2(sqrt(a), sqrt(1 - a))

    return earthRadius * c
}

extension Double {
    var radians: Double {
        self * .pi / 180
    }
}
