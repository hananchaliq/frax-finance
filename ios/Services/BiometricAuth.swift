import CryptoKit
import Foundation
import LocalAuthentication

struct BiometricResult {
    let success: Bool
    let message: String?
    let cancelled: Bool
}

/// Strictly Biometric-Only Authentication (Face ID / Touch ID ONLY — NEVER prompts iPhone Device Passcode!)
/// Plus Salted SHA-256 6-Digit Frax In-App PIN Vault.
final class BiometricAuth {
    static var biometryLabel: String {
        let ctx = LAContext()
        var err: NSError?
        _ = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        switch ctx.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Face ID"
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

    static func canUseBiometricsOnly() -> Bool {
        let ctx = LAContext()
        var error: NSError?
        return ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    /// Evaluates ONLY Face ID / Touch ID (`deviceOwnerAuthenticationWithBiometrics`) with `localizedFallbackTitle = ""`
    /// so iOS NEVER asks for the user's iPhone Passcode — any cancel/fallback returns straight to Frax's in-app 6-digit PIN!
    static func authenticate(reason: String = "Buka Frax dengan Face ID") async -> BiometricResult {
        let context = LAContext()
        // Empty fallback title hides Apple's "Enter Password" button so system passcode is NEVER triggered!
        context.localizedFallbackTitle = ""
        context.localizedCancelTitle = "Pakai PIN Frax"

        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            let laCode = (error as? LAError)?.code
            let msg: String
            switch laCode {
            case .biometryNotEnrolled:
                msg = "Face ID belum diaktifkan di Pengaturan iPhone. Gunakan PIN Frax."
            case .biometryLockout:
                msg = "Face ID terkunci sementara. Silakan masukkan PIN Frax."
            case .biometryNotAvailable:
                msg = "Izinkan akses Face ID untuk Frax di Pengaturan iPhone."
            default:
                msg = "Biometrik tidak tersedia. Gunakan PIN Frax."
            }
            return BiometricResult(success: false, message: msg, cancelled: false)
        }

        return await withCheckedContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, evalError in
                if success {
                    continuation.resume(returning: BiometricResult(success: true, message: nil, cancelled: false))
                } else {
                    let laErr = evalError as? LAError
                    switch laErr?.code {
                    case .userCancel, .appCancel, .systemCancel, .userFallback:
                        continuation.resume(returning: BiometricResult(success: false, message: nil, cancelled: true))
                    case .biometryLockout:
                        continuation.resume(returning: BiometricResult(success: false, message: "Face ID terlalu banyak percobaan. Masukkan PIN Frax.", cancelled: false))
                    case .authenticationFailed:
                        continuation.resume(returning: BiometricResult(success: false, message: "Wajah tidak cocok. Coba lagi atau pakai PIN Frax.", cancelled: false))
                    default:
                        continuation.resume(returning: BiometricResult(success: false, message: "Gunakan PIN Frax untuk membuka.", cancelled: false))
                    }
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
