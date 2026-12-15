import AppIntents
import Foundation

struct RecordFraxTransactionIntent: AppIntent {
    static var title: LocalizedStringResource = "Catat Transaksi di Frax"
    static var description = IntentDescription("Mencatat mutasi masuk atau keluar dari notifikasi/email bank & e-wallet secara real-time.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Teks Notifikasi / Mutasi")
    var notificationText: String

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let parsed = EmailMutasiParser.parse(notificationText) else {
            return .result(dialog: "Format transaksi tidak dikenali.")
        }
        FraxStore.shared.ingestParsedMutasi(parsed, rawText: notificationText, source: .autoDetect)
        return .result(dialog: "Frax mencatat \(parsed.merchant) \(formatIDR(parsed.amount)) di \(parsed.institution).")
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
