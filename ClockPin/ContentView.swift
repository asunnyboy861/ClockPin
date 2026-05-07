import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var companies: [Company]
    @State private var selectedTab: Int = 0

    var body: some View {
        Group {
            if companies.isEmpty {
                OnboardingView()
            } else {
                mainTabView
            }
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            ClockInView()
                .tabItem {
                    Label("Clock", systemImage: "clock.badge.checkmark.fill")
                }
                .tag(0)

            HoursView()
                .tabItem {
                    Label("Hours", systemImage: "list.bullet.clipboard.fill")
                }
                .tag(1)

            TeamMapView()
                .tabItem {
                    Label("Map", systemImage: "map.fill")
                }
                .tag(2)

            MoreView()
                .tabItem {
                    Label("More", systemImage: "ellipsis.circle.fill")
                }
                .tag(3)
        }
        .tint(Color.cpBlue)
    }
}

struct MoreView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    TeamListView()
                } label: {
                    Label("Team", systemImage: "person.2.fill")
                }

                NavigationLink {
                    JobSiteListView()
                } label: {
                    Label("Job Sites", systemImage: "mappin.and.ellipse")
                }

                NavigationLink {
                    SettingsView()
                } label: {
                    Label("Settings", systemImage: "gearshape.fill")
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("More")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Company.self, Employee.self, JobSite.self, TimeEntry.self], inMemory: true)
}
