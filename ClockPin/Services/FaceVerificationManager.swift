import Foundation
import LocalAuthentication

@Observable
final class FaceVerificationManager {
    var isFaceIDAvailable: Bool = false
    var lastVerificationResult: Bool? = nil
    var verificationError: String? = nil

    init() {
        checkAvailability()
    }

    func checkAvailability() {
        let context = LAContext()
        var error: NSError?
        isFaceIDAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    func verifyFace() async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Use Passcode Instead"

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else {
            verificationError = "Face ID not available"
            lastVerificationResult = false
            return false
        }

        do {
            let reason = "Verify your identity to clock in"
            let success = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
            lastVerificationResult = success
            verificationError = nil
            return success
        } catch {
            verificationError = error.localizedDescription
            lastVerificationResult = false
            return false
        }
    }
}
