import Foundation

@Observable
final class ExportManager {
    var isExporting: Bool = false
    var exportError: String? = nil

    func exportCSV(entries: [TimeEntry]) -> URL? {
        isExporting = true
        defer { isExporting = false }

        var csv = "Employee,Job Site,Clock In,Clock Out,Duration (hours),Within Geofence,Face Verified,Note\n"

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        for entry in entries {
            let employeeName = entry.employee?.name ?? "Unknown"
            let siteName = entry.jobSite?.name ?? "No Site"
            let clockIn = dateFormatter.string(from: entry.clockInTime)
            let clockOut = entry.clockOutTime.map { dateFormatter.string(from: $0) } ?? "Still Clocked In"
            let durationHours = entry.duration.map { String(format: "%.2f", $0 / 3600) } ?? "N/A"
            let geofence = entry.isWithinGeofence ? "Yes" : "No"
            let faceVerified = entry.isFaceVerified ? "Yes" : "No"
            let note = entry.note.replacingOccurrences(of: ",", with: ";")

            csv += "\(employeeName),\(siteName),\(clockIn),\(clockOut),\(durationHours),\(geofence),\(faceVerified),\(note)\n"
        }

        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "ClockPin_Timesheet_\(formatDateForFilename()).csv"
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            try csv.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            exportError = error.localizedDescription
            return nil
        }
    }

    private func formatDateForFilename() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        return formatter.string(from: Date())
    }
}
