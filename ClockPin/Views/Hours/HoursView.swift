import SwiftUI
import SwiftData

struct HoursView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TimeEntry.clockInTime, order: .reverse) private var timeEntries: [TimeEntry]
    @Query private var employees: [Employee]

    @State private var selectedEmployee: Employee? = nil
    @State private var selectedWeek: Date = Date()
    @State private var showExportSheet: Bool = false
    @State private var exportManager = ExportManager()

    private var filteredEntries: [TimeEntry] {
        let startOfWeek = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedWeek))!
        let endOfWeek = Calendar.current.date(byAdding: .day, value: 7, to: startOfWeek)!

        return timeEntries.filter { entry in
            entry.clockInTime >= startOfWeek && entry.clockInTime < endOfWeek &&
            (selectedEmployee == nil || entry.employee?.id == selectedEmployee?.id)
        }
    }

    private var totalHours: Double {
        filteredEntries.reduce(0.0) { total, entry in
            if let duration = entry.duration {
                return total + duration
            }
            return total + Date().timeIntervalSince(entry.clockInTime)
        } / 3600
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.cpBackground.ignoresSafeArea()

                VStack(spacing: 16) {
                    weekSelector
                    employeeFilter
                    weeklySummary
                    entryList
                }
                .padding()
            }
            .navigationTitle("Hours")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showExportSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(isPresented: $showExportSheet) {
                if let url = exportManager.exportCSV(entries: filteredEntries) {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    private var weekSelector: some View {
        HStack {
            Button {
                withAnimation { selectedWeek = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: selectedWeek)! }
            } label: {
                Image(systemName: "chevron.left")
            }

            Spacer()

            Text(weekString)
                .font(.headline)
                .foregroundStyle(Color.cpTextPrimary)

            Spacer()

            Button {
                withAnimation { selectedWeek = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: selectedWeek)! }
            } label: {
                Image(systemName: "chevron.right")
            }
        }
        .cardStyle()
    }

    private var employeeFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedEmployee == nil) {
                    selectedEmployee = nil
                }
                ForEach(employees.filter(\.isActive)) { employee in
                    FilterChip(title: employee.name, isSelected: selectedEmployee?.id == employee.id) {
                        selectedEmployee = employee
                    }
                }
            }
        }
    }

    private var weeklySummary: some View {
        HStack(spacing: 16) {
            SummaryCard(title: "Total Hours", value: String(format: "%.1f", totalHours), color: .cpBlue)
            SummaryCard(title: "Entries", value: "\(filteredEntries.count)", color: .cpGreen)
            SummaryCard(title: "On-Site", value: "\(filteredEntries.filter(\.isWithinGeofence).count)", color: .cpOrange)
        }
    }

    private var entryList: some View {
        List {
            ForEach(groupedByDate, id: \.date) { group in
                Section(group.date.fullDateString) {
                    ForEach(group.entries) { entry in
                        TimeEntryRow(entry: entry)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private var weekString: String {
        let start = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedWeek))!
        let end = Calendar.current.date(byAdding: .day, value: 6, to: start)!
        return "\(start.mediumDateString) - \(end.mediumDateString)"
    }

    private struct DateGroup: Identifiable {
        let id = UUID()
        let date: Date
        let entries: [TimeEntry]
    }

    private var groupedByDate: [DateGroup] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: filteredEntries) { entry in
            calendar.startOfDay(for: entry.clockInTime)
        }
        return groups
            .map { DateGroup(date: $0.key, entries: $0.value) }
            .sorted { $0.date > $1.date }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.cpBlue : Color.cpCard)
                .foregroundStyle(isSelected ? .white : Color.cpTextPrimary)
                .clipShape(Capsule())
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(Color.cpTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .cardStyle()
    }
}

struct TimeEntryRow: View {
    let entry: TimeEntry

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.employee?.name ?? "Unknown")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.cpTextPrimary)
                Text(entry.jobSite?.name ?? "No Site")
                    .font(.caption)
                    .foregroundStyle(Color.cpTextSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(entry.clockInTime.shortTimeString)
                if let out = entry.clockOutTime {
                    Text(out.shortTimeString)
                        .foregroundStyle(Color.cpTextSecondary)
                }
            }
            .font(.subheadline)

            VStack(alignment: .trailing, spacing: 4) {
                Text(entry.durationString)
                    .font(.subheadline)
                    .fontWeight(.medium)
                HStack(spacing: 4) {
                    if entry.isFaceVerified {
                        Image(systemName: "face.smiling.fill")
                            .font(.caption2)
                            .foregroundStyle(Color.cpGreen)
                    }
                    Circle()
                        .fill(entry.isWithinGeofence ? Color.cpGreen : Color.cpRed)
                        .frame(width: 6, height: 6)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
