import SwiftUI
import StoreKit

struct SubscriptionView: View {
    @Bindable var subscriptionManager: SubscriptionManager
    @State private var selectedTier: String = "pro"

    var body: some View {
        ZStack {
            Color.cpBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    currentPlanBanner

                    tierSelector

                    if selectedTier == "pro" {
                        planCard(
                            title: "Pro Team",
                            subtitle: "Up to 15 employees",
                            monthlyPrice: "$9.99/mo",
                            yearlyPrice: "$89.99/yr",
                            features: [
                                "Up to 15 employees",
                                "90-day timesheet history",
                                "Overtime alerts",
                                "Team map view",
                                "CloudKit sync",
                                "PDF export",
                                "10 job sites"
                            ],
                            productIDs: ["com.zzoutuo.ClockPin.pro.monthly", "com.zzoutuo.ClockPin.pro.yearly"]
                        )
                    } else {
                        planCard(
                            title: "Business",
                            subtitle: "Up to 50 employees",
                            monthlyPrice: "$24.99/mo",
                            yearlyPrice: "$224.99/yr",
                            features: [
                                "Up to 50 employees",
                                "Unlimited timesheet history",
                                "Unlimited job sites",
                                "Advanced reporting",
                                "Manager dashboard",
                                "Custom overtime rules",
                                "Priority support"
                            ],
                            productIDs: ["com.zzoutuo.ClockPin.business.monthly", "com.zzoutuo.ClockPin.business.yearly"]
                        )
                    }

                    Text("14-day free trial for first-time subscribers")
                        .font(.caption)
                        .foregroundStyle(Color.cpTextSecondary)
                }
                .padding()
            }
        }
        .navigationTitle("Subscription")
    }

    private var currentPlanBanner: some View {
        HStack {
            Image(systemName: "checkmark.seal.fill")
                .foregroundStyle(Color.cpGreen)
            Text("Current plan: \(subscriptionManager.subscriptionTier.capitalized)")
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.cpGreen.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var tierSelector: some View {
        HStack(spacing: 0) {
            Button {
                selectedTier = "pro"
            } label: {
                Text("Pro")
                    .font(.subheadline)
                    .fontWeight(selectedTier == "pro" ? .bold : .regular)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTier == "pro" ? Color.cpBlue : Color.cpCard)
                    .foregroundStyle(selectedTier == "pro" ? .white : Color.cpTextPrimary)
            }

            Button {
                selectedTier = "business"
            } label: {
                Text("Business")
                    .font(.subheadline)
                    .fontWeight(selectedTier == "business" ? .bold : .regular)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTier == "business" ? Color.cpBlue : Color.cpCard)
                    .foregroundStyle(selectedTier == "business" ? .white : Color.cpTextPrimary)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func planCard(title: String, subtitle: String, monthlyPrice: String, yearlyPrice: String, features: [String], productIDs: [String]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.cpTextPrimary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color.cpTextSecondary)
            }

            HStack(spacing: 16) {
                VStack {
                    Text(monthlyPrice)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.cpBlue)
                    Text("Monthly")
                        .font(.caption)
                        .foregroundStyle(Color.cpTextSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.cpBlue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack {
                    Text(yearlyPrice)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.cpGreen)
                    Text("Yearly (Save 25%)")
                        .font(.caption)
                        .foregroundStyle(Color.cpTextSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.cpGreen.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            Divider()

            ForEach(features, id: \.self) { feature in
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.cpGreen)
                        .font(.caption)
                    Text(feature)
                        .font(.subheadline)
                        .foregroundStyle(Color.cpTextPrimary)
                }
            }

            if subscriptionManager.subscriptionTier == "free" {
                let monthlyProduct = subscriptionManager.products.first { $0.id == productIDs[0] }
                let yearlyProduct = subscriptionManager.products.first { $0.id == productIDs[1] }

                VStack(spacing: 12) {
                    if let product = yearlyProduct {
                        Button {
                            Task { await subscriptionManager.purchase(product) }
                        } label: {
                            Text("Subscribe Yearly")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.cpGreen)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    if let product = monthlyProduct {
                        Button {
                            Task { await subscriptionManager.purchase(product) }
                        } label: {
                            Text("Subscribe Monthly")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.cpBlue)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
        }
        .cardStyle()
    }
}
