import Foundation
import SwiftData

@Model
final class TimeEntry {
    var id: UUID = UUID()
    var clockInTime: Date = Date()
    var clockOutTime: Date? = nil
    var clockInLatitude: Double = 0.0
    var clockInLongitude: Double = 0.0
    var clockOutLatitude: Double = 0.0
    var clockOutLongitude: Double = 0.0
    var isWithinGeofence: Bool = true
    var isFaceVerified: Bool = false
    var note: String = ""
    var isSynced: Bool = false

    var employee: Employee?
    var jobSite: JobSite?

    var duration: TimeInterval? {
        guard let out = clockOutTime else { return nil }
        return out.timeIntervalSince(clockInTime)
    }

    var durationString: String {
        guard let d = duration else {
            let elapsed = Date().timeIntervalSince(clockInTime)
            return formatDuration(elapsed)
        }
        return formatDuration(d)
    }

    private func formatDuration(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = Int(interval) % 3600 / 60
        return String(format: "%dh %02dm", hours, minutes)
    }

    init(clockInTime: Date = Date(), employee: Employee? = nil, jobSite: JobSite? = nil) {
        self.id = UUID()
        self.clockInTime = clockInTime
        self.employee = employee
        self.jobSite = jobSite
    }
}
