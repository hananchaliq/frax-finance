import CryptoKit
import Foundation

/// Zero-Knowledge Cross-Device Account & Cloud Vault Sync Service for Frax v8.
/// - Ties encrypted AES-256-GCM vault directly to the user's account (email + password-derived key).
/// - Automatically syncs encrypted vault to Apple iCloud Account KV Store (NSUbiquitousKeyValueStore)
///   AND optional custom HTTPS Cloud Sync endpoint so switching phones only requires logging in!
/// - Also retains portable `FRAX1:` encrypted recovery tokens for offline/cross-OS backup.
final class AuthSyncService {
    static let shared = AuthSyncService()

    private let sessionKey = "frax_user_session"
    private let accountRegistryKey = "frax_account_registry_v8"
    private let cloudUrlKey = "frax_cloud_sync_url"
    private let cloudAnonKey = "frax_cloud_sync_key"

    private struct AccountRecord: Codable {
        let email: String
        let displayName: String
        let passwordHash: String
        let vaultId: String
    }

    func hashPassword(_ password: String, salt: String) -> String {
        let data = Data("\(salt)::\(password)".utf8)
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func accountCloudKey(for email: String) -> String {
        let clean = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let digest = SHA256.hash(data: Data("FRAX_ACCT_V8::\(clean)".utf8))
        return "frax_v8_" + digest.prefix(12).map { String(format: "%02x", $0) }.joined()
    }

    private func vaultSymmetricKey(email: String, passwordHash: String) -> SymmetricKey {
        let clean = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let keyMaterial = SHA256.hash(data: Data("FRAX-CLOUD-AES256::\(clean)::\(passwordHash)".utf8))
        return SymmetricKey(data: keyMaterial)
    }

    // MARK: - Register & Login (Multi-Account + Automatic Cloud Account Discovery!)

    func register(email: String, displayName: String, password: String) -> FraxUserSession {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let hash = hashPassword(password, salt: cleanEmail)
        let session = FraxUserSession(
            email: cleanEmail,
            displayName: displayName.isEmpty ? "Frax Member" : displayName,
            passwordHash: hash,
            vaultId: accountCloudKey(for: cleanEmail)
        )
        saveSession(session)
        upsertAccountRecord(session)
        return session
    }

    func login(email: String, password: String) -> (session: FraxUserSession, cloudVaultData: Data?)? {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let candidateHash = hashPassword(password, salt: cleanEmail)

        // 1. Check local multi-account registry / current session
        if let rec = loadAccountRegistry()[cleanEmail], rec.passwordHash == candidateHash {
            let session = FraxUserSession(email: rec.email, displayName: rec.displayName, passwordHash: rec.passwordHash, vaultId: rec.vaultId)
            saveSession(session)
            let cloudData = pullAccountCloudVault(email: cleanEmail, passwordHash: candidateHash)
            return (session, cloudData)
        }

        if let existing = currentSession(), existing.email == cleanEmail && existing.passwordHash == candidateHash {
            let cloudData = pullAccountCloudVault(email: cleanEmail, passwordHash: candidateHash)
            return (existing, cloudData)
        }

        // 2. Seamless Move-Phone Account Recovery: decrypt from Apple iCloud Account KV Store using email + password!
        if let cloudData = pullAccountCloudVault(email: cleanEmail, passwordHash: candidateHash) {
            let name = cleanEmail.components(separatedBy: "@").first?.capitalized ?? "Frax Member"
            let restored = FraxUserSession(email: cleanEmail, displayName: name, passwordHash: candidateHash, vaultId: accountCloudKey(for: cleanEmail))
            saveSession(restored)
            upsertAccountRecord(restored)
            return (restored, cloudData)
        }

        return nil
    }

    func currentSession() -> FraxUserSession? {
        guard let raw = KeychainService.read(key: sessionKey),
              let data = raw.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(FraxUserSession.self, from: data)
    }

    func saveSession(_ session: FraxUserSession) {
        if let data = try? JSONEncoder().encode(session),
           let str = String(data: data, encoding: .utf8) {
            KeychainService.save(key: sessionKey, value: str)
        }
    }

    func logout() {
        KeychainService.delete(key: sessionKey)
    }

    private func loadAccountRegistry() -> [String: AccountRecord] {
        guard let raw = KeychainService.read(key: accountRegistryKey),
              let data = raw.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: AccountRecord].self, from: data) else { return [:] }
        return dict
    }

    private func upsertAccountRecord(_ session: FraxUserSession) {
        var dict = loadAccountRegistry()
        dict[session.email] = AccountRecord(email: session.email, displayName: session.displayName, passwordHash: session.passwordHash, vaultId: session.vaultId)
        if let data = try? JSONEncoder().encode(dict),
           let str = String(data: data, encoding: .utf8) {
            KeychainService.save(key: accountRegistryKey, value: str)
        }
    }

    // MARK: - Automatic Account-Bound iCloud Encrypted Vault Sync (Move Phones with Just Account Login!)

    @discardableResult
    func syncAccountCloudVault(_ jsonData: Data, session: FraxUserSession) -> Bool {
        let key = vaultSymmetricKey(email: session.email, passwordHash: session.passwordHash)
        guard let sealed = try? AES.GCM.seal(jsonData, using: key),
              let combined = sealed.combined else { return false }
        let cloudKey = accountCloudKey(for: session.email)
        let store = NSUbiquitousKeyValueStore.default
        store.set(combined, forKey: cloudKey)
        store.synchronize()
        return true
    }

    func pullAccountCloudVault(email: String, passwordHash: String) -> Data? {
        let cloudKey = accountCloudKey(for: email)
        let store = NSUbiquitousKeyValueStore.default
        store.synchronize()
        guard let blob = store.data(forKey: cloudKey),
              let box = try? AES.GCM.SealedBox(combined: blob) else { return nil }
        let key = vaultSymmetricKey(email: email, passwordHash: passwordHash)
        return try? AES.GCM.open(box, using: key)
    }

    // MARK: - Portable Encrypted Vault Backup (Cross-Platform iOS <-> Android Offline Fallback)

    func exportEncryptedVault(_ jsonData: Data, passphrase: String) -> String? {
        let keyData = SHA256.hash(data: Data("FRAX-VAULT-\(passphrase)".utf8))
        let key = SymmetricKey(data: keyData)
        guard let sealed = try? AES.GCM.seal(jsonData, using: key),
              let combined = sealed.combined else { return nil }
        return "FRAX1:" + combined.base64EncodedString()
    }

    func importEncryptedVault(_ token: String, passphrase: String) -> Data? {
        let clean = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean.hasPrefix("FRAX1:"),
              let raw = Data(base64Encoded: String(clean.dropFirst(6))) else { return nil }
        let keyData = SHA256.hash(data: Data("FRAX-VAULT-\(passphrase)".utf8))
        let key = SymmetricKey(data: keyData)
        guard let box = try? AES.GCM.SealedBox(combined: raw),
              let decrypted = try? AES.GCM.open(box, using: key) else { return nil }
        return decrypted
    }

    // MARK: - Optional Custom HTTPS Cloud Sync (Supabase / Custom REST)

    var savedCloudURL: String { KeychainService.read(key: cloudUrlKey) ?? "" }

    func saveCloudConfig(url: String, apiKey: String) {
        KeychainService.save(key: cloudUrlKey, value: url.trimmingCharacters(in: .whitespacesAndNewlines))
        if !apiKey.isEmpty {
            KeychainService.save(key: cloudAnonKey, value: apiKey.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    func pushCloudBackup(_ jsonData: Data, session: FraxUserSession) async -> String {
        _ = syncAccountCloudVault(jsonData, session: session)
        guard let url = URL(string: savedCloudURL), url.scheme == "https" else {
            return "Vault Akun tersinkron di iCloud Terenkripsi (AES-256)."
        }
        let key = vaultSymmetricKey(email: session.email, passwordHash: session.passwordHash)
        let encryptedB64 = (try? AES.GCM.seal(jsonData, using: key).combined?.base64EncodedString()) ?? jsonData.base64EncodedString()

        var req = URLRequest(url: url, timeoutInterval: 15)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let apiKey = KeychainService.read(key: cloudAnonKey) {
            req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            req.setValue(apiKey, forHTTPHeaderField: "apikey")
        }
        let body: [String: Any] = [
            "account_key": session.vaultId,
            "email": session.email,
            "updated_at": ISO8601DateFormatter().string(from: Date()),
            "vault_encrypted_b64": encryptedB64
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        do {
            let (_, resp) = try await URLSession.shared.data(for: req)
            if let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) {
                return "Sinkronisasi Cloud Akun berhasil."
            }
            return "Tersimpan di iCloud Akun (server HTTPS mengembalikan error)."
        } catch {
            return "Tersimpan di iCloud Akun (offline mode)."
        }
    }

    func pullRemoteCloudBackup(session: FraxUserSession) async -> Data? {
        guard let base = URL(string: savedCloudURL), base.scheme == "https",
              var comps = URLComponents(url: base, resolvingAgainstBaseURL: false) else {
            return pullAccountCloudVault(email: session.email, passwordHash: session.passwordHash)
        }
        comps.queryItems = [URLQueryItem(name: "account_key", value: session.vaultId)]
        guard let url = comps.url else { return nil }
        var req = URLRequest(url: url, timeoutInterval: 15)
        if let apiKey = KeychainService.read(key: cloudAnonKey) {
            req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            req.setValue(apiKey, forHTTPHeaderField: "apikey")
        }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let b64 = json["vault_encrypted_b64"] as? String,
                  let raw = Data(base64Encoded: b64),
                  let box = try? AES.GCM.SealedBox(combined: raw) else {
                return pullAccountCloudVault(email: session.email, passwordHash: session.passwordHash)
            }
            let key = vaultSymmetricKey(email: session.email, passwordHash: session.passwordHash)
            return try? AES.GCM.open(box, using: key)
        } catch {
            return pullAccountCloudVault(email: session.email, passwordHash: session.passwordHash)
        }
    }
}
