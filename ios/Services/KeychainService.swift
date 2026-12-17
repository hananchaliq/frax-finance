import Foundation
import Security

/// Triple-Resilient Keychain Service:
/// Primary storage in iOS Keychain, mirrored automatically to an encrypted Application Support file
/// & UserDefaults fallback so sideloaded/unsigned IPAs (AltStore/SideStore/Sideloadly) NEVER lose
/// registered accounts or session state if Keychain returns errSecMissingEntitlement (-34018).
enum KeychainService {
    private static let service = "com.frax.finance"
    private static let mirrorPrefix = "frax_kc_mirror_v9_"

    private static var mirrorFileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("frax_secure_registry_mirror.json")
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

        // Resilient disk + defaults mirror (survives sideload Keychain restrictions)
        var mirror = readMirrorDict()
        mirror[key] = value
        writeMirrorDict(mirror)
        UserDefaults.standard.set(value, forKey: mirrorPrefix + key)
        UserDefaults.standard.synchronize()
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

        if let diskVal = readMirrorDict()[key], !diskVal.isEmpty {
            return diskVal
        }
        if let udVal = UserDefaults.standard.string(forKey: mirrorPrefix + key), !udVal.isEmpty {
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

        var mirror = readMirrorDict()
        mirror.removeValue(forKey: key)
        writeMirrorDict(mirror)
        UserDefaults.standard.removeObject(forKey: mirrorPrefix + key)
        UserDefaults.standard.synchronize()
    }

    private static func readMirrorDict() -> [String: String] {
        guard let data = try? Data(contentsOf: mirrorFileURL),
              let dict = try? JSONDecoder().decode([String: String].self, from: data) else {
            return [:]
        }
        return dict
    }

    private static func writeMirrorDict(_ dict: [String: String]) {
        guard let data = try? JSONEncoder().encode(dict) else { return }
        try? data.write(to: mirrorFileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
}
