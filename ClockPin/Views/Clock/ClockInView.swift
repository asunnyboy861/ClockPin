import SwiftUI
import SwiftData
import CoreLocation

struct ClockInView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<TimeEntry> { $0.clockOutTime == nil }, sort: \TimeEntry.clockInTime, order: .reverse)
    private var activeEntries: [TimeEntry]
    @Query private var employees: [Employee]
    @Query private var jobSites: [JobSite]

    @State private var locationManager = LocationManager()
    @State private var faceVerification = FaceVerificationManager()
    @State private var selectedEmployee: Employee? = nil
    @State private var selectedJobSite: JobSite? = nil
    @State private var isClockingIn: Bool = false
    @State private var showFaceVerification: Bool = false
    @State private var clockInSuccess: Bool = false
    @State private var showEmployeePicker: Bool = false
    @State private var showSitePicker: Bool = false
    @State private var pulseAnimation: Bool = false

    private var currentEmployee: Employee? {
        selectedEmployee ?? employees.first(where: { $0.role == "employee" && $0.isActive })
    }

    private var isClockedIn: Bool {
        guard let emp = currentEmployee else { return false }
        return activeEntries.contains { $0.employee?.id == emp.id }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.cpBackground.ignoresSafeArea()

                VStack(spacing: 24) {
                    employeeSelector
                    siteSelector
                    gpsStatusView
                    Spacer()
                    clockButton
                    Spacer()
                    if isClockedIn {
                        activeSessionView
                    }
                }
                .padding()
            }
            .navigationTitle("Clock In")
        }
        .onAppear {
            locationManager.requestWhenInUseAuthorization()
            locationManager.startUpdatingLocation()
            pulseAnimation = true
        }
    }

    private var employeeSelector: some View {
        Button {
            showEmployeePicker = true
        } label: {
            HStack {
                Image(systemName: "person.circle.fill")
                    .foregroundStyle(Color.cpBlue)
                Text(currentEmployee?.name ?? "Select Employee")
                    .foregroundStyle(Color.cpTextPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.cpTextSecondary)
            }
            .cardStyle()
        }
        .sheet(isPresented: $showEmployeePicker) {
            NavigationStack {
                List(employees.filter(\.isActive)) { employee in
                    Button(employee.name) {
                        selectedEmployee = employee
                        showEmployeePicker = false
                    }
                }
                .navigationTitle("Select Employee")
            }
        }
    }

    private var siteSelector: some View {
        Button {
            showSitePicker = true
        } label: {
            HStack {
                Image(systemName: "location.circle.fill")
                    .foregroundStyle(Color.cpBlue)
                Text(selectedJobSite?.name ?? "Select Job Site")
                    .foregroundStyle(Color.cpTextPrimary)
                Spacer()
                if let site = selectedJobSite, let dist = locationManager.distance(to: site.coordinate) {
                    Text(String(format: "%.0fm", dist))
                        .font(.caption)
                        .foregroundStyle(dist <= site.radius ? Color.cpGreen : Color.cpRed)
                }
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.cpTextSecondary)
            }
            .cardStyle()
        }
        .sheet(isPresented: $showSitePicker) {
            NavigationStack {
                List(jobSites.filter(\.isActive)) { site in
                    Button(site.name) {
                        selectedJobSite = site
                        showSitePicker = false
                    }
                }
                .navigationTitle("Select Job Site")
            }
        }
    }

    private var gpsStatusView: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(locationManager.isLocationAvailable ? Color.cpGreen : Color.cpRed)
                .frame(width: 8, height: 8)
            Text(locationManager.isLocationAvailable ? "GPS Active" : "GPS Unavailable")
                .font(.caption)
                .foregroundStyle(Color.cpTextSecondary)
        }
    }

    private var clockButton: some View {
        Button {
            handleClockAction()
        } label: {
            ZStack {
                Circle()
                    .fill(isClockedIn ? Color.cpRed : Color.cpGreen)
                    .frame(width: 180, height: 180)
                    .scaleEffect(pulseAnimation && isClockedIn ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulseAnimation)

                VStack(spacing: 8) {
                    Image(systemName: isClockedIn ? "hand.raised.fill" : "hand.tap.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.white)
                    Text(isClockedIn ? "CLOCK OUT" : "CLOCK IN")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                }
            }
        }
        .disabled(isClockingIn || !locationManager.isLocationAvailable)
        .sensoryFeedback(.impact(weight: .heavy), trigger: clockInSuccess)
    }

    private var activeSessionView: some View {
        Group {
            if let entry = activeEntries.first(where: { $0.employee?.id == currentEmployee?.id }) {
                VStack(spacing: 8) {
                    Text("Clocked in since \(entry.clockInTime.shortTimeString)")
                        .font(.subheadline)
                        .foregroundStyle(Color.cpTextSecondary)
                    if let site = entry.jobSite {
                        Label(site.name, systemImage: "location.fill")
                            .font(.caption)
                            .foregroundStyle(Color.cpBlue)
                    }
                }
                .cardStyle()
            }
        }
    }

    private func handleClockAction() {
        if isClockedIn {
            clockOut()
        } else {
            clockIn()
        }
    }

    private func clockIn() {
        guard let employee = currentEmployee else { return }
        guard let location = locationManager.currentLocation else { return }

        isClockingIn = true

        if faceVerification.isFaceIDAvailable {
            showFaceVerification = true
        } else {
            performClockIn(employee: employee, faceVerified: false)
        }
    }

    private func performClockIn(employee: Employee, faceVerified: Bool) {
        guard let location = locationManager.currentLocation else {
            isClockingIn = false
            return
        }

        let entry = TimeEntry(clockInTime: Date(), employee: employee, jobSite: selectedJobSite)
        entry.clockInLatitude = location.coordinate.latitude
        entry.clockInLongitude = location.coordinate.longitude
        entry.isFaceVerified = faceVerified

        if let site = selectedJobSite {
            entry.isWithinGeofence = locationManager.isWithinGeofence(
                coordinate: site.coordinate,
                radius: site.radius
            )
        }

        modelContext.insert(entry)
        clockInSuccess.toggle()
        isClockingIn = false
    }

    private func clockOut() {
        guard let employee = currentEmployee else { return }
        guard let entry = activeEntries.first(where: { $0.employee?.id == employee.id }) else { return }
        guard let location = locationManager.currentLocation else { return }

        entry.clockOutTime = Date()
        entry.clockOutLatitude = location.coordinate.latitude
        entry.clockOutLongitude = location.coordinate.longitude

        if let site = entry.jobSite {
            entry.isWithinGeofence = locationManager.isWithinGeofence(
                coordinate: site.coordinate,
                radius: site.radius
            )
        }

        clockInSuccess.toggle()
    }
}
