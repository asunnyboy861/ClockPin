import Foundation

enum AppConstants {
    static let appName = "ClockPin"
    static let bundleId = "com.zzoutuo.ClockPin"
    static let contactEmail = "iocompile67692@gmail.com"
    static let privacyPolicyURL = "https://asunnyboy861.github.io/ClockPin/privacy"
    static let termsOfServiceURL = "https://asunnyboy861.github.io/ClockPin/terms"
    static let supportURL = "https://asunnyboy861.github.io/ClockPin/support"

    enum Subscription {
        static let freeMaxEmployees = 3
        static let proMaxEmployees = 15
        static let businessMaxEmployees = 50
        static let freeHistoryDays = 7
        static let proHistoryDays = 90
    }

    enum Geofence {
        static let defaultRadius: Double = 100.0
        static let minRadius: Double = 30.0
        static let maxRadius: Double = 500.0
    }

    enum Overtime {
        static let dailyThresholdHours: Double = 8.0
        static let weeklyThresholdHours: Double = 40.0
    }
}
