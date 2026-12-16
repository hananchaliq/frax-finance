import CryptoKit
import Foundation
import LocalAuthentication

struct BiometricResult {
    let success: Bool
    let message: String?
}

/// Real Working Biometric (Face ID / Touch ID / Device Passcode) & Salted SHA-256 6-Digit PIN Vault!
final class BiometricAuth {
    static var biometryLabel: String {
        let ctx = LAContext()
        var err: NSError?
        _ = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        switch ctx.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Biometrik / Passcode"
        }
    }

    static var biometryIcon: String {
        let ctx = LAContext()
        var err: NSError?
        _ = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        switch ctx.biometryType {
        case .touchID: return "touchid"
        default: return "faceid"
        }
    }

    static func canUseBiometricsOrPasscode() -> Bool {
        let ctx = LAContext()
        var error: NSError?
        return ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
            || ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    static func authenticate(reason: String = "Buka Brankas Frax dengan Face ID") async -> BiometricResult {
        let context = LAContext()
        context.localizedCancelTitle = "Pakai PIN"
        var error: NSError?

        let policy: LAPolicy
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            policy = .deviceOwnerAuthenticationWithBiometrics
        } else if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            policy = .deviceOwnerAuthentication
        } else {
            return BiometricResult(
                success: false,
                message: "Face ID / Touch ID belum diatur di Pengaturan iPhone ini."
            )
        }

        return await withCheckedContinuation { continuation in
            context.evaluatePolicy(policy, localizedReason: reason) { success, evalError in
                if success {
                    continuation.resume(returning: BiometricResult(success: true, message: nil))
                } else {
                    let msg = evalError?.localizedDescription ?? "Verifikasi biometrik dibatalkan."
                    continuation.resume(returning: BiometricResult(success: false, message: msg))
                }
            }
        }
    }
}

/// Salted SHA-256 6-Digit PIN Vault (Backed by Triple-Resilient KeychainService)
enum FraxPinVault {
    private static let pinHashKey = "frax_pin_sha256_v10"

    static var hasPin: Bool {
        !(KeychainService.read(key: pinHashKey) ?? "").isEmpty
    }

    static func hashPin(_ pin: String) -> String {
        let digest = SHA256.hash(data: Data("FRAX-PIN-SALT-V10::\(pin)".utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func savePin(_ pin: String) {
        guard pin.count == 6, pin.allSatisfy(\.isNumber) else { return }
        KeychainService.save(key: pinHashKey, value: hashPin(pin))
    }

    static func verifyPin(_ pin: String) -> Bool {
        guard let stored = KeychainService.read(key: pinHashKey), !stored.isEmpty else { return false }
        return stored == hashPin(pin)
    }

    static func clearPin() {
        KeychainService.delete(key: pinHashKey)
    }
}
