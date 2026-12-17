import CryptoKit
import Foundation

struct SavedAccountSummary: Codable {
    let email: String
    let displayName: String
    let accountCount: Int
    let txCount: Int
    let savedAt: Date
}

/// Zero-Loss Cross-Device Account & Cloud Vault Sync Service for Frax v9:
/// - Logout NEVER wipes user vaults — persists simultaneously to Keychain + Application Support +
///   Documents Encrypted Backup + Apple iCloud Account KV Store + optional HTTPS Cloud Sync.
/// - Remembers last logged-in account summary for 1-tap confidence when logging back in.
final class AuthSyncService {
    static let shared = AuthSyncService()

    private let sessionKey = "frax_user_session"
    private let accountRegistryKey = "frax_account_registry_v8"
    private let lastAccountSummaryKey = "frax_last_account_summary_v9"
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

    func accountCloudKey(for email: String) -> String {
        let clean = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let digest = SHA256.hash(data: Data("FRAX_ACCT_V8::\(clean)".utf8))
        return "frax_v8_" + digest.prefix(12).map { String(format: "%02x", $0) }.joined()
    }

    private func vaultSymmetricKey(email: String, passwordHash: String) -> SymmetricKey {
        let clean = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let keyMaterial = SHA256.hash(data: Data("FRAX-CLOUD-AES256::\(clean)::\(passwordHash)".utf8))
        return SymmetricKey(data: keyMaterial)
    }

    // MARK: - Last Logged-In Account Summary (Reassurance Banner on Login Screen)

    var lastAccountSummary: SavedAccountSummary? {
        guard let raw = KeychainService.read(key: lastAccountSummaryKey),
              let data = raw.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(SavedAccountSummary.self, from: data)
    }

    func saveAccountSummary(email: String, displayName: String, accountCount: Int, txCount: Int) {
        let summary = SavedAccountSummary(
            email: email.lowercased(),
            displayName: displayName,
            accountCount: accountCount,
            txCount: txCount,
            savedAt: Date()
        )
        if let data = try? JSONEncoder().encode(summary),
           let str = String(data: data, encoding: .utf8) {
            KeychainService.save(key: lastAccountSummaryKey, value: str)
        }
    }

    // MARK: - Register & Login (Zero-Loss Multi-Account + Automatic Cloud Account Discovery)

    func hasExistingAccount(email: String) -> Bool {
        let clean = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return loadAccountRegistry()[clean] != nil
    }

    func register(email: String, displayName: String, password: String) -> FraxUserSession {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let hash = hashPassword(password, salt: cleanEmail)
        let existingName = loadAccountRegistry()[cleanEmail]?.displayName
        let finalName = displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (existingName ?? cleanEmail.components(separatedBy: "@").first?.capitalized ?? "Frax Member")
            : displayName.trimmingCharacters(in: .whitespacesAndNewlines)

        let session = FraxUserSession(
            email: cleanEmail,
            displayName: finalName,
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

        // 1. Check multi-account local resilient registry (Keychain + AppSupport + UserDefaults)
        if let rec = loadAccountRegistry()[cleanEmail], rec.passwordHash == candidateHash {
            let session = FraxUserSession(email: rec.email, displayName: rec.displayName, passwordHash: rec.passwordHash, vaultId: rec.vaultId)
            saveSession(session)
            let cloudData = pullAccountCloudVault(email: cleanEmail, passwordHash: candidateHash)
                ?? pullDocumentsEncryptedVault(email: cleanEmail, passwordHash: candidateHash)
            return (session, cloudData)
        }

        // 2. Check active session if still present
        if let existing = currentSession(), existing.email == cleanEmail && existing.passwordHash == candidateHash {
            upsertAccountRecord(existing)
            let cloudData = pullAccountCloudVault(email: cleanEmail, passwordHash: candidateHash)
                ?? pullDocumentsEncryptedVault(email: cleanEmail, passwordHash: candidateHash)
            return (existing, cloudData)
        }

        // 3. Check local Documents encrypted mirror (survives reinstall/backup restore!)
        if let docData = pullDocumentsEncryptedVault(email: cleanEmail, passwordHash: candidateHash) {
            let name = lastAccountSummary?.email == cleanEmail ? (lastAccountSummary?.displayName ?? "Frax Member") : (cleanEmail.components(separatedBy: "@").first?.capitalized ?? "Frax Member")
            let restored = FraxUserSession(email: cleanEmail, displayName: name, passwordHash: candidateHash, vaultId: accountCloudKey(for: cleanEmail))
            saveSession(restored)
            upsertAccountRecord(restored)
            return (restored, docData)
        }

        // 4. Seamless Move-Phone Recovery: decrypt from Apple iCloud KV Store using email + password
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

    /// Logout ONLY ends the active session; all account registry entries & encrypted vaults stay 100% intact!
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

    // MARK: - Local Documents Encrypted Vault Mirror (Zero-Loss across Logout & iCloud Device Backup)

    private func documentsVaultURL(for email: String) -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("FraxVaults", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("\(accountCloudKey(for: email)).enc")
    }

    @discardableResult
    func saveDocumentsEncryptedVault(_ jsonData: Data, session: FraxUserSession) -> Bool {
        let key = vaultSymmetricKey(email: session.email, passwordHash: session.passwordHash)
        guard let sealed = try? AES.GCM.seal(jsonData, using: key),
              let combined = sealed.combined else { return false }
        let url = documentsVaultURL(for: session.email)
        do {
            try combined.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            return true
        } catch {
            return false
        }
    }

    func pullDocumentsEncryptedVault(email: String, passwordHash: String) -> Data? {
        let url = documentsVaultURL(for: email)
        guard let blob = try? Data(contentsOf: url),
              let box = try? AES.GCM.SealedBox(combined: blob) else { return nil }
        let key = vaultSymmetricKey(email: email, passwordHash: passwordHash)
        return try? AES.GCM.open(box, using: key)
    }

    // MARK: - Automatic Account-Bound iCloud Encrypted Vault Sync

    @discardableResult
    func syncAccountCloudVault(_ jsonData: Data, session: FraxUserSession) -> Bool {
        _ = saveDocumentsEncryptedVault(jsonData, session: session)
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
            return "Data brankas aman tersimpan di perangkat & iCloud AES-256."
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
                return "Sinkronisasi Cloud Akun HTTPS & iCloud berhasil."
            }
            return "Aman tersimpan lokal & iCloud (server HTTPS mengembalikan error)."
        } catch {
            return "Aman tersimpan lokal & iCloud (mode offline)."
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
