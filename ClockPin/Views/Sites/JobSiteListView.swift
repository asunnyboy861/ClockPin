import SwiftUI
import SwiftData
import MapKit
import CoreLocation

struct JobSiteListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JobSite.name) private var jobSites: [JobSite]

    @State private var showAddSite: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.cpBackground.ignoresSafeArea()

                List {
                    ForEach(jobSites) { site in
                        JobSiteRow(jobSite: site)
                    }
                    .onDelete(perform: deleteSite)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Job Sites")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSite = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSite) {
                AddJobSiteView()
            }
            .overlay {
                if jobSites.isEmpty {
                    ContentUnavailableView(
                        "No Job Sites",
                        systemImage: "mappin.and.ellipse",
                        description: Text("Add your first job site to enable geofencing")
                    )
                }
            }
        }
    }

    private func deleteSite(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(jobSites[index])
        }
    }
}

struct JobSiteRow: View {
    let jobSite: JobSite

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.cpBlue.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "location.fill")
                    .foregroundStyle(Color.cpBlue)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(jobSite.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.cpTextPrimary)
                Text(jobSite.address)
                    .font(.caption)
                    .foregroundStyle(Color.cpTextSecondary)
                Text(String(format: "Radius: %.0fm", jobSite.radius))
                    .font(.caption2)
                    .foregroundStyle(Color.cpTextSecondary)
            }

            Spacer()

            Circle()
                .fill(jobSite.isActive ? Color.cpGreen : Color.cpRed)
                .frame(width: 8, height: 8)
        }
        .padding(.vertical, 4)
    }
}

struct AddJobSiteView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var companies: [Company]

    @State private var name: String = ""
    @State private var address: String = ""
    @State private var latitude: String = ""
    @State private var longitude: String = ""
    @State private var radius: String = "100"
    @State private var searchQuery: String = ""
    @State private var searchResults: [MKMapItem] = []
    @State private var region: MKCoordinateRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )

    var body: some View {
        NavigationStack {
            Form {
                Section("Site Details") {
                    TextField("Site Name", text: $name)
                    TextField("Address", text: $address)
                    TextField("Radius (meters)", text: $radius)
                        .keyboardType(.numberPad)
                }

                Section("Location") {
                    TextField("Search address", text: $searchQuery)
                        .textInputAutocapitalization(.never)
                        .onSubmit { searchAddress() }

                    Map(initialPosition: .region(region)) {
                        if let lat = Double(latitude), let lon = Double(longitude) {
                            Annotation("Site", coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon)) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title)
                                    .foregroundStyle(Color.cpRed)
                            }
                        }
                    }
                    .frame(height: 200)

                    HStack {
                        TextField("Latitude", text: $latitude)
                            .keyboardType(.decimalPad)
                        TextField("Longitude", text: $longitude)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("Add Job Site")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addSite()
                    }
                    .disabled(name.isEmpty || Double(latitude) == nil || Double(longitude) == nil)
                }
            }
        }
    }

    private func searchAddress() {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchQuery
        request.region = region

        Task {
            let search = MKLocalSearch(request: request)
            let response = try? await search.start()
            if let item = response?.mapItems.first {
                let placemark = item.placemark
                latitude = String(placemark.coordinate.latitude)
                longitude = String(placemark.coordinate.longitude)
                address = placemark.title ?? ""
                region = MKCoordinateRegion(
                    center: placemark.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )
            }
        }
    }

    private func addSite() {
        guard let lat = Double(latitude), let lon = Double(longitude), let rad = Double(radius) else { return }
        let site = JobSite(name: name, address: address, latitude: lat, longitude: lon, radius: rad)
        if let company = companies.first {
            site.company = company
        }
        modelContext.insert(site)
        dismiss()
    }
}
