import Foundation
import SwiftData

@Model
final class Company {
    var id: UUID = UUID()
    var name: String = ""
    var subscriptionTier: String = "free"
    var subscriptionExpiry: Date? = nil
    var maxEmployees: Int = 3
    var createdAt: Date = Date()

    @Relationship(deleteRule: .cascade, inverse: \Employee.company)
    var employees: [Employee] = []

    @Relationship(deleteRule: .cascade, inverse: \JobSite.company)
    var jobSites: [JobSite] = []

    var canAddEmployee: Bool {
        let activeCount = employees.filter(\.isActive).count
        return activeCount < maxEmployees
    }

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.subscriptionTier = "free"
        self.maxEmployees = 3
        self.createdAt = Date()
    }
}
