import Foundation
import LocalAuthentication

enum BiometricType {
    case none
    case faceID
    case touchID
}

@MainActor
final class BiometricAuthService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var authError: String?

    func canUseBiometrics() -> BiometricType {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }
        switch context.biometryType {
        case .faceID: return .faceID
        case .touchID: return .touchID
        default: return .none
        }
    }

    func authenticate() async -> Bool {
        let context = LAContext()
        context.localizedReason = String(localized: "auth.biometric.reason")

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: String(localized: "auth.biometric.reason")
            )
            await MainActor.run {
                isAuthenticated = success
                authError = nil
            }
            return success
        } catch {
            // Fall back to device passcode
            do {
                let success = try await context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: String(localized: "auth.passcode.reason")
                )
                await MainActor.run {
                    isAuthenticated = success
                    authError = nil
                }
                return success
            } catch {
                await MainActor.run {
                    isAuthenticated = false
                    authError = error.localizedDescription
                }
                return false
            }
        }
    }
}
