import SwiftUI
import SwiftData
import MapKit

struct TeamMapView: View {
    @Query(filter: #Predicate<TimeEntry> { $0.clockOutTime == nil }) private var activeEntries: [TimeEntry]
    @Query private var jobSites: [JobSite]

    @State private var position: MapCameraPosition = .automatic
    @State private var selectedEntry: TimeEntry? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                Map(position: $position, selection: $selectedEntry) {
                    ForEach(jobSites.filter(\.isActive)) { site in
                        MapCircle(center: site.coordinate, radius: site.radius)
                            .foregroundStyle(Color.cpBlue.opacity(0.15))
                            .stroke(Color.cpBlue.opacity(0.4), lineWidth: 2)
                            .tag(site.id)
                    }

                    ForEach(activeEntries) { entry in
                        if entry.clockInLatitude != 0 {
                            Annotation(entry.employee?.name ?? "Unknown", coordinate: CLLocationCoordinate2D(latitude: entry.clockInLatitude, longitude: entry.clockInLongitude)) {
                                EmployeeMarker(isOnSite: entry.isWithinGeofence)
                            }
                        }
                    }
                }
                .mapStyle(.standard)

                VStack {
                    Spacer()
                    activeCountBanner
                }
                .padding()
            }
            .navigationTitle("Team Map")
        }
    }

    private var activeCountBanner: some View {
        HStack {
            Circle()
                .fill(Color.cpGreen)
                .frame(width: 8, height: 8)
            Text("\(activeEntries.count) employee\(activeEntries.count == 1 ? "" : "s") clocked in")
                .font(.subheadline)
                .foregroundStyle(Color.cpTextPrimary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }
}

struct EmployeeMarker: View {
    let isOnSite: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(isOnSite ? Color.cpGreen : Color.cpOrange)
                .frame(width: 32, height: 32)
            Image(systemName: "person.fill")
                .font(.caption)
                .foregroundStyle(.white)
        }
    }
}
