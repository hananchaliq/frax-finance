import CryptoKit
import Foundation

/// Cross-Device Auth + Cloud Vault Sync Service for Frax.
/// Supports local salted SHA-256 credentials in Keychain, optional HTTPS Cloud Sync endpoint (Supabase/REST),
/// and AES-GCM encrypted `.frax` portable backup strings so moving between iOS and Android keeps all data intact.
final class AuthSyncService {
    static let shared = AuthSyncService()

    private let sessionKey = "frax_user_session"
    private let cloudUrlKey = "frax_cloud_sync_url"
    private let cloudAnonKey = "frax_cloud_sync_key"

    func hashPassword(_ password: String, salt: String) -> String {
        let data = Data("\(salt)::\(password)".utf8)
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    func register(email: String, displayName: String, password: String) -> FraxUserSession {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let hash = hashPassword(password, salt: cleanEmail)
        let session = FraxUserSession(
            email: cleanEmail,
            displayName: displayName.isEmpty ? "Frax Member" : displayName,
            passwordHash: hash,
            vaultId: UUID().uuidString
        )
        saveSession(session)
        return session
    }

    func login(email: String, password: String) -> FraxUserSession? {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let existing = currentSession() else { return nil }
        let candidate = hashPassword(password, salt: cleanEmail)
        if existing.email == cleanEmail && existing.passwordHash == candidate {
            return existing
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

    // MARK: - Portable Encrypted Vault Backup (Cross-Platform iOS <-> Android)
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

    // MARK: - Optional HTTPS Cloud Sync (Supabase / Custom REST)
    var savedCloudURL: String { KeychainService.read(key: cloudUrlKey) ?? "" }

    func saveCloudConfig(url: String, apiKey: String) {
        KeychainService.save(key: cloudUrlKey, value: url.trimmingCharacters(in: .whitespacesAndNewlines))
        if !apiKey.isEmpty {
            KeychainService.save(key: cloudAnonKey, value: apiKey.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    func pushCloudBackup(_ jsonData: Data, email: String) async -> String {
        guard let url = URL(string: savedCloudURL), url.scheme == "https" else {
            return "Vault lokal terenkripsi siap. Masukkan URL HTTPS Cloud Sync jika ingin auto-push ke server."
        }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let key = KeychainService.read(key: cloudAnonKey) {
            req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
            req.setValue(key, forHTTPHeaderField: "apikey")
        }
        let body: [String: Any] = [
            "email": email,
            "updated_at": ISO8601DateFormatter().string(from: Date()),
            "vault_b64": jsonData.base64EncodedString()
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        do {
            let (_, resp) = try await URLSession.shared.data(for: req)
            if let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) {
                return "Sinkronisasi Cloud berhasil ✓"
            }
            return "Server Cloud mengembalikan error. Data tetap aman tersimpan lokal."
        } catch {
            return "Offline: data tetap aman di Vault perangkat."
        }
    }
}
