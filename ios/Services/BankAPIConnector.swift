import CryptoKit
import Foundation

struct APISyncResult {
    let syncedCount: Int
    let message: String
}

final class BankAPIConnector {
    static let shared = BankAPIConnector()

    private let endpointKey = "frax_api_endpoint"
    private let tokenKey = "frax_api_token"
    private let hmacKey = "frax_api_hmac"

    var savedEndpoint: String { KeychainService.read(key: endpointKey) ?? "" }
    var hasAPIToken: Bool { !(KeychainService.read(key: tokenKey) ?? "").isEmpty }

    func saveCredentials(endpoint: String, bearerToken: String, hmacSecret: String) {
        KeychainService.save(key: endpointKey, value: endpoint.trimmingCharacters(in: .whitespacesAndNewlines))
        if !bearerToken.isEmpty { KeychainService.save(key: tokenKey, value: bearerToken) }
        if !hmacSecret.isEmpty { KeychainService.save(key: hmacKey, value: hmacSecret) }
    }

    func signPayload(_ payload: String, secret: String) -> String {
        let key = SymmetricKey(data: Data(secret.utf8))
        let sig = HMAC<SHA256>.authenticationCode(for: Data(payload.utf8), using: key)
        return sig.map { String(format: "%02x", $0) }.joined()
    }

    @MainActor
    func syncNow(store: FraxStore) async -> APISyncResult {
        guard let url = URL(string: savedEndpoint), url.scheme == "https" else {
            return APISyncResult(syncedCount: 0, message: "Endpoint harus memakai HTTPS yang valid.")
        }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.httpMethod = "GET"
        if let token = KeychainService.read(key: tokenKey), !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let ts = String(Int(Date().timeIntervalSince1970))
        req.setValue(ts, forHTTPHeaderField: "X-Timestamp")
        if let sec = KeychainService.read(key: hmacKey), !sec.isEmpty {
            req.setValue(signPayload(ts, secret: sec), forHTTPHeaderField: "X-Signature")
        }

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                return APISyncResult(syncedCount: 0, message: "Server menolak koneksi. Cek Token/Endpoint.")
            }
            if let items = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                var count = 0
                for item in items {
                    if let raw = item["raw"] as? String, let parsed = EmailMutasiParser.parse(raw) {
                        store.ingestParsedMutasi(parsed, rawText: raw, source: .apiSync)
                        count += 1
                    } else if let amount = item["amount"] as? Double {
                        let inst = (item["institution"] as? String) ?? "Akun"
                        let merch = (item["merchant"] as? String) ?? "API Sync"
                        let typeStr = (item["type"] as? String)?.lowercased() ?? "expense"
                        let txType: TransactionType = (typeStr == "income" || typeStr == "cr") ? .income : .expense
                        let parsed = ParsedMutasi(
                            institution: inst,
                            merchant: merch,
                            amount: amount,
                            type: txType,
                            category: (item["category"] as? String) ?? "API Sync",
                            accountLast4: item["last4"] as? String,
                            confidence: 0.99,
                            matchedSignal: "Bank API JSON Terverifikasi",
                            dedupHash: "api_\(inst)_\(Int(amount))_\(merch)"
                        )
                        store.ingestParsedMutasi(parsed, rawText: "API: \(inst) \(merch)", source: .apiSync)
                        count += 1
                    }
                }
                return APISyncResult(syncedCount: count, message: "Tersinkron \(count) transaksi real-time.")
            }
            return APISyncResult(syncedCount: 0, message: "Terhubung HTTPS, tidak ada mutasi baru.")
        } catch {
            return APISyncResult(syncedCount: 0, message: "Gagal konek: \(error.localizedDescription)")
        }
    }
}
