import CryptoKit
import Foundation
import Security

/// Thread-Safe Encrypted Keychain Service (Silent / DND / Locked-Screen & Sideload Resilient):
/// - Primary storage in iOS Keychain (`kSecAttrAccessibleAfterFirstUnlock`)
/// - Secondary AES-256-GCM encrypted Application Support mirror (`isExcludedFromBackup = true`) protected by NSLock
///   so unsigned/sideloaded IPAs (AltStore/SideStore/Sideloadly) never lose sessions if Keychain returns -34018.
/// - Read-only legacy migration fallback from old UserDefaults keys; never writes new secrets to UserDefaults!
enum KeychainService {
    private static let service = "com.frax.finance"
    private static let mirrorPrefix = "frax_kc_mirror_v9_"
    private static let mirrorLock = NSLock()
    private static let mirrorKeyMaterial = "frax.local.mirror.v15.1.com.frax.finance.aes256"

    private static var mirrorFileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("frax_secure_registry_mirror.enc")
    }

    private static var legacyPlainMirrorURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return dir.appendingPathComponent("frax_secure_registry_mirror.json")
    }

    private static var mirrorSymmetricKey: SymmetricKey {
        let digest = SHA256.hash(data: Data(mirrorKeyMaterial.utf8))
        return SymmetricKey(data: digest)
    }

    static func save(key: String, value: String) {
        if let data = value.data(using: .utf8) {
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: key
            ]
            SecItemDelete(query as CFDictionary)
            var newItem = query
            newItem[kSecValueData as String] = data
            newItem[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            SecItemAdd(newItem as CFDictionary, nil)
        }

        mirrorLock.lock()
        var mirror = readMirrorDictLocked()
        mirror[key] = value
        writeMirrorDictLocked(mirror)
        mirrorLock.unlock()

        // Clean any legacy plaintext UserDefaults copy so secrets aren't duplicated in plist
        UserDefaults.standard.removeObject(forKey: mirrorPrefix + key)
    }

    static func read(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        if SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
           let data = result as? Data,
           let str = String(data: data, encoding: .utf8), !str.isEmpty {
            return str
        }

        mirrorLock.lock()
        let diskVal = readMirrorDictLocked()[key]
        mirrorLock.unlock()
        if let diskVal, !diskVal.isEmpty {
            return diskVal
        }

        // One-way migration read for older Frax installs
        if let udVal = UserDefaults.standard.string(forKey: mirrorPrefix + key), !udVal.isEmpty {
            save(key: key, value: udVal)
            return udVal
        }
        return nil
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)

        mirrorLock.lock()
        var mirror = readMirrorDictLocked()
        mirror.removeValue(forKey: key)
        writeMirrorDictLocked(mirror)
        mirrorLock.unlock()

        UserDefaults.standard.removeObject(forKey: mirrorPrefix + key)
    }

    private static func readMirrorDictLocked() -> [String: String] {
        if let sealedBytes = try? Data(contentsOf: mirrorFileURL),
           let box = try? AES.GCM.SealedBox(combined: sealedBytes),
           let plain = try? AES.GCM.open(box, using: mirrorSymmetricKey),
           let dict = try? JSONDecoder().decode([String: String].self, from: plain) {
            return dict
        }
        // Seamless one-time migration from legacy plaintext JSON mirror
        if let legacyData = try? Data(contentsOf: legacyPlainMirrorURL),
           let dict = try? JSONDecoder().decode([String: String].self, from: legacyData) {
            writeMirrorDictLocked(dict)
            try? FileManager.default.removeItem(at: legacyPlainMirrorURL)
            return dict
        }
        return [:]
    }

    private static func writeMirrorDictLocked(_ dict: [String: String]) {
        guard let plain = try? JSONEncoder().encode(dict),
              let sealed = try? AES.GCM.seal(plain, using: mirrorSymmetricKey),
              let combined = sealed.combined else { return }
        var url = mirrorFileURL
        try? combined.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        var resourceValues = URLResourceValues()
        resourceValues.isExcludedFromBackup = true
        try? url.setResourceValues(resourceValues)
    }
}
