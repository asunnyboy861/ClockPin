import Foundation
import SwiftData
import CoreLocation

@Model
final class JobSite {
    var id: UUID = UUID()
    var name: String = ""
    var address: String = ""
    var latitude: Double = 0.0
    var longitude: Double = 0.0
    var radius: Double = 100.0
    var isActive: Bool = true
    var createdAt: Date = Date()
    var company: Company?

    @Relationship(deleteRule: .cascade, inverse: \TimeEntry.jobSite)
    var timeEntries: [TimeEntry] = []

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    init(name: String, address: String = "", latitude: Double, longitude: Double, radius: Double = 100.0) {
        self.id = UUID()
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.isActive = true
        self.createdAt = Date()
    }
}
