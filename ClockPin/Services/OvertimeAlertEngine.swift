import Foundation
import SwiftData

@Observable
final class OvertimeAlertEngine {
    var dailyOvertimeThreshold: Double = 8.0 * 3600
    var weeklyOvertimeThreshold: Double = 40.0 * 3600
    var pendingAlerts: [OvertimeAlert] = []

    struct OvertimeAlert: Identifiable {
        let id = UUID()
        let employeeName: String
        let type: OvertimeType
        let hours: Double
        let timestamp: Date

        enum OvertimeType {
            case daily
            case weekly
        }
    }

    func checkOvertime(for employee: Employee, entries: [TimeEntry]) {
        let today = Calendar.current.startOfDay(for: Date())
        let weekStart = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))!

        let todayEntries = entries.filter { $0.clockInTime >= today && $0.employee?.id == employee.id }
        let weekEntries = entries.filter { $0.clockInTime >= weekStart && $0.employee?.id == employee.id }

        let dailyHours = calculateTotalHours(entries: todayEntries)
        let weeklyHours = calculateTotalHours(entries: weekEntries)

        if dailyHours > dailyOvertimeThreshold {
            let alert = OvertimeAlert(
                employeeName: employee.name,
                type: .daily,
                hours: dailyHours / 3600,
                timestamp: Date()
            )
            pendingAlerts.append(alert)
        }

        if weeklyHours > weeklyOvertimeThreshold {
            let alert = OvertimeAlert(
                employeeName: employee.name,
                type: .weekly,
                hours: weeklyHours / 3600,
                timestamp: Date()
            )
            pendingAlerts.append(alert)
        }
    }

    private func calculateTotalHours(entries: [TimeEntry]) -> Double {
        entries.reduce(0.0) { total, entry in
            if let duration = entry.duration {
                return total + duration
            } else {
                return total + Date().timeIntervalSince(entry.clockInTime)
            }
        }
    }

    func clearAlerts() {
        pendingAlerts.removeAll()
    }
}
