import SwiftUI
import SwiftData
import StoreKit

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var companies: [Company]
    @State private var subscriptionManager = SubscriptionManager()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.cpBackground.ignoresSafeArea()

                List {
                    companySection
                    subscriptionSection
                    exportSection
                    legalSection
                    aboutSection
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
        }
    }

    private var companySection: some View {
        Section("Company") {
            if let company = companies.first {
                HStack {
                    Label("Company", systemImage: "building.2.fill")
                    Spacer()
                    Text(company.name)
                        .foregroundStyle(Color.cpTextSecondary)
                }
                HStack {
                    Label("Plan", systemImage: "star.fill")
                    Spacer()
                    Text(company.subscriptionTier.capitalized)
                        .foregroundStyle(subscriptionManager.subscriptionTier == "free" ? Color.cpOrange : Color.cpGreen)
                }
            }
        }
    }

    private var subscriptionSection: some View {
        Section("Subscription") {
            NavigationLink {
                SubscriptionView(subscriptionManager: subscriptionManager)
            } label: {
                Label("Manage Subscription", systemImage: "creditcard.fill")
            }

            HStack {
                Label("Team Limit", systemImage: "person.2.fill")
                Spacer()
                Text("Up to \(subscriptionManager.maxEmployees)")
                    .foregroundStyle(Color.cpTextSecondary)
            }
        }
    }

    private var exportSection: some View {
        Section("Data") {
            NavigationLink {
                ExportView()
            } label: {
                Label("Export Timesheets", systemImage: "square.and.arrow.up")
            }
        }
    }

    private var legalSection: some View {
        Section("Legal") {
            Link(destination: URL(string: AppConstants.privacyPolicyURL)!) {
                Label("Privacy Policy", systemImage: "hand.raised.fill")
            }
            Link(destination: URL(string: AppConstants.termsOfServiceURL)!) {
                Label("Terms of Service", systemImage: "doc.text.fill")
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            NavigationLink {
                ContactSupportView()
            } label: {
                Label("Contact Support", systemImage: "envelope.fill")
            }
            HStack {
                Label("Version", systemImage: "info.circle.fill")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    .foregroundStyle(Color.cpTextSecondary)
            }
        }
    }
}
