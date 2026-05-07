import SwiftUI
import SwiftData

struct ExportView: View {
    @Query(sort: \TimeEntry.clockInTime, order: .reverse) private var timeEntries: [TimeEntry]
    @State private var exportManager = ExportManager()
    @State private var showShareSheet: Bool = false
    @State private var exportedFileURL: URL? = nil
    @State private var selectedRange: ExportRange = .thisWeek

    enum ExportRange: String, CaseIterable {
        case thisWeek = "This Week"
        case thisMonth = "This Month"
        case lastMonth = "Last Month"
        case allTime = "All Time"
    }

    private var filteredEntries: [TimeEntry] {
        let now = Date()
        let calendar = Calendar.current

        switch selectedRange {
        case .thisWeek:
            let start = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
            return timeEntries.filter { $0.clockInTime >= start }
        case .thisMonth:
            let start = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            return timeEntries.filter { $0.clockInTime >= start }
        case .lastMonth:
            let thisMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            let lastMonthStart = calendar.date(byAdding: .month, value: -1, to: thisMonthStart)!
            return timeEntries.filter { $0.clockInTime >= lastMonthStart && $0.clockInTime < thisMonthStart }
        case .allTime:
            return timeEntries
        }
    }

    var body: some View {
        ZStack {
            Color.cpBackground.ignoresSafeArea()

            VStack(spacing: 20) {
                Picker("Range", selection: $selectedRange) {
                    ForEach(ExportRange.allCases, id: \.self) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                VStack(spacing: 8) {
                    Text("\(filteredEntries.count) entries")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.cpTextPrimary)
                    Text("Ready to export")
                        .font(.subheadline)
                        .foregroundStyle(Color.cpTextSecondary)
                }
                .cardStyle()
                .padding(.horizontal)

                Button {
                    exportedFileURL = exportManager.exportCSV(entries: filteredEntries)
                    if exportedFileURL != nil {
                        showShareSheet = true
                    }
                } label: {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Export as CSV")
                    }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.cpBlue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
                .disabled(filteredEntries.isEmpty)

                if let error = exportManager.exportError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(Color.cpRed)
                        .padding(.horizontal)
                }

                Spacer()
            }
            .padding(.top, 32)
        }
        .navigationTitle("Export")
        .sheet(isPresented: $showShareSheet) {
            if let url = exportedFileURL {
                ShareSheet(items: [url])
            }
        }
    }
}
