import Foundation
import StoreKit

@Observable
final class SubscriptionManager {
    var products: [Product] = []
    var currentSubscription: Product? = nil
    var subscriptionTier: String = "free"
    var isLoading: Bool = false

    private let productIDs = [
        "com.zzoutuo.ClockPin.pro.monthly",
        "com.zzoutuo.ClockPin.pro.yearly",
        "com.zzoutuo.ClockPin.business.monthly",
        "com.zzoutuo.ClockPin.business.yearly"
    ]

    init() {
        Task {
            await loadProducts()
            await checkSubscriptionStatus()
        }
    }

    func loadProducts() async {
        isLoading = true
        do {
            products = try await Product.products(for: productIDs)
        } catch {
            products = []
        }
        isLoading = false
    }

    func checkSubscriptionStatus() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if productIDs.contains(transaction.productID) {
                    subscriptionTier = transaction.productID.contains("pro") ? "pro" : "business"
                    currentSubscription = products.first { $0.id == transaction.productID }
                    return
                }
            }
        }
        subscriptionTier = "free"
        currentSubscription = nil
    }

    func purchase(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    await checkSubscriptionStatus()
                    return true
                }
            case .pending, .userCancelled:
                return false
            @unknown default:
                return false
            }
        } catch {
            return false
        }
        return false
    }

    var maxEmployees: Int {
        switch subscriptionTier {
        case "pro": return 15
        case "business": return 50
        default: return 3
        }
    }

    var canUseTeamMap: Bool {
        subscriptionTier != "free"
    }

    var canUseOvertimeAlerts: Bool {
        subscriptionTier != "free"
    }

    var canUsePDFExport: Bool {
        subscriptionTier != "free"
    }
}
