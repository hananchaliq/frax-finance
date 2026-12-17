import AppIntents
import Foundation
import UniformTypeIdentifiers

/// Headless Background Text/Notification/Email Mutasi Recorder (`openAppWhenRun = false`)
/// - Runs 100% silently in background via iOS Shortcuts Automation (Email/SMS/Clipboard) EVEN IN SILENT / DO NOT DISTURB / LOCKED SCREEN MODE!
/// - Synchronously flushes vault to disk (`immediateSave: true`) BEFORE iOS suspends the intent process!
struct RecordFraxTransactionIntent: AppIntent {
    static var title: LocalizedStringResource = "Catat Transaksi di Frax"
    static var description = IntentDescription("Mencatat mutasi masuk, keluar, atau transfer lintas dompet (mis. DANA ke ShopeePay) secara otomatis bahkan saat mode hening / Jangan Ganggu.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Teks Notifikasi / Email / Mutasi")
    var notificationText: String

    static var parameterSummary: some ParameterSummary {
        Summary("Catat mutasi \(\.$notificationText) di Frax")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let parsed = EmailMutasiParser.parse(notificationText) else {
            return .result(dialog: "Nominal Rp tidak ditemukan dalam teks notifikasi.")
        }
        FraxStore.shared.ensureVaultLoadedForBackgroundIntent()
        if FraxStore.shared.currentUser == nil {
            return .result(dialog: "Silakan login ke akun Frax terlebih dahulu agar mutasi otomatis tersimpan.")
        }
        if FraxStore.shared.accounts.isEmpty {
            return .result(dialog: "Tambahkan minimal 1 dompet atau kartu di Frax terlebih dahulu.")
        }
        let saved = FraxStore.shared.ingestParsedMutasi(parsed, rawText: notificationText, source: .autoDetect, immediateSave: true)
        if saved {
            if let cp = parsed.counterpartyInstitution, !cp.isEmpty {
                return .result(dialog: "Transfer \(parsed.institution) ↔ \(cp) sebesar \(formatIDR(parsed.amount)) berhasil tercatat di Frax.")
            }
            let dir = parsed.type == .income ? "Pemasukan" : "Pengeluaran"
            return .result(dialog: "\(dir) \(formatIDR(parsed.amount)) (\(parsed.merchant)) tercatat di \(parsed.institution).")
        }
        return .result(dialog: "Mutasi sudah tercatat sebelumnya atau auto-detect sedang nonaktif.")
    }
}

/// Headless Background Receipt / Transfer Screenshot OCR Recorder (`openAppWhenRun = false`)
/// - Pair with iPhone Back Tap / Action Button / Shortcuts ("Take Screenshot -> Catat Bukti Transfer di Frax")!
/// - Works in Silent / Do Not Disturb mode for DANA, ShopeePay, GoPay, OVO, BCA, Mandiri, BRI, BNI!
struct RecordFraxReceiptIntent: AppIntent {
    static var title: LocalizedStringResource = "Catat Bukti Transfer (Screenshot) di Frax"
    static var description = IntentDescription("Membaca otomatis gambar screenshot bukti transfer DANA, ShopeePay, GoPay, atau m-banking lewat Apple Vision OCR lalu memperbarui saldo dompet di Frax.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Gambar Screenshot / Bukti Transfer", supportedTypeIdentifiers: ["public.image"])
    var receiptImage: IntentFile

    static var parameterSummary: some ParameterSummary {
        Summary("Scan bukti transfer \(\.$receiptImage) di Frax")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let data = receiptImage.data
        guard !data.isEmpty,
              let ocrText = await ReceiptOCRService.extractText(from: data),
              let parsed = EmailMutasiParser.parse(ocrText) else {
            return .result(dialog: "Nominal transaksi tidak terbaca dari screenshot ini.")
        }
        FraxStore.shared.ensureVaultLoadedForBackgroundIntent()
        if FraxStore.shared.currentUser == nil {
            return .result(dialog: "Silakan login ke akun Frax terlebih dahulu sebelum scan bukti transfer.")
        }
        if FraxStore.shared.accounts.isEmpty {
            return .result(dialog: "Tambahkan minimal 1 dompet atau kartu di Frax terlebih dahulu.")
        }
        let saved = FraxStore.shared.ingestParsedMutasi(parsed, rawText: ocrText, source: .ocr, immediateSave: true)
        if saved {
            if let cp = parsed.counterpartyInstitution, !cp.isEmpty {
                return .result(dialog: "Bukti transfer \(parsed.institution) ↔ \(cp) \(formatIDR(parsed.amount)) berhasil dicatat di Frax.")
            }
            return .result(dialog: "Bukti transaksi \(formatIDR(parsed.amount)) (\(parsed.merchant)) tercatat di \(parsed.institution).")
        }
        return .result(dialog: "Transaksi dari screenshot ini sudah tercatat sebelumnya.")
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
            shortTitle: "Catat Mutasi Frax",
            systemImageName: "creditcard.and.123"
        )
        AppShortcut(
            intent: RecordFraxReceiptIntent(),
            phrases: [
                "Scan bukti transfer di \(.applicationName)",
                "Catat screenshot di \(.applicationName)"
            ],
            shortTitle: "Scan Bukti Frax",
            systemImageName: "doc.viewfinder"
        )
    }
}
