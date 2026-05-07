import Foundation
import SwiftData
import CoreLocation

@Model
final class Employee {
    var id: UUID = UUID()
    var name: String = ""
    var role: String = "employee"
    var email: String = ""
    var phone: String = ""
    var faceTemplateData: Data? = nil
    var isActive: Bool = true
    var createdAt: Date = Date()
    var company: Company?

    @Relationship(deleteRule: .cascade, inverse: \TimeEntry.employee)
    var timeEntries: [TimeEntry] = []

    init(name: String, role: String = "employee", email: String = "", phone: String = "") {
        self.id = UUID()
        self.name = name
        self.role = role
        self.email = email
        self.phone = phone
        self.isActive = true
        self.createdAt = Date()
    }
}
