import AppIntents
import Foundation

struct RecordFraxTransactionIntent: AppIntent {
    static var title: LocalizedStringResource = "Catat Transaksi di Frax"
    static var description = IntentDescription("Mencatat mutasi masuk atau keluar dari notifikasi atau email bank & e-wallet.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Teks Notifikasi / Mutasi")
    var notificationText: String

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let parsed = EmailMutasiParser.parse(notificationText) else {
            return .result(dialog: "Nominal transaksi tidak ditemukan dalam teks notifikasi.")
        }
        FraxStore.shared.ensureVaultLoadedForBackgroundIntent()
        let saved = FraxStore.shared.ingestParsedMutasi(parsed, rawText: notificationText, source: .autoDetect)
        if saved {
            let dir = parsed.type == .income ? "Pemasukan" : "Pengeluaran"
            return .result(dialog: "\(dir) \(formatIDR(parsed.amount)) (\(parsed.merchant)) tercatat di \(parsed.institution).")
        }
        return .result(dialog: "Mutasi tidak dicatat (duplikat baru saja tercatat atau auto-detect nonaktif).")
    }
}

struct FraxShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: RecordFraxTransactionIntent(),
            phrases: [
                "Catat transaksi di \(.applicationName)",
                "Simpan mutasi ke \(.applicationName)"
            ],
            shortTitle: "Catat Frax",
            systemImageName: "creditcard.and.123"
        )
    }
}
