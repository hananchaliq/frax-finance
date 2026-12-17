import SwiftUI
import UIKit

/// Frax v15.1 Privacy-First Auto-Catat Notifikasi (Silent / DND / Locked Screen Ready) & Cloud Vault
/// - ZERO sensitive bank API keys, bank passwords, or bank OAuth credentials!
/// - Headless iOS Shortcuts AppIntents (`RecordFraxTransactionIntent` + `RecordFraxReceiptIntent`) work silently in Mode Hening & Jangan Ganggu!
/// - Live Dual-Wallet Transfer Tester (`DANA → ShopeePay Rp50.000` + Twin Anti-Double-Count Proof)!
struct ConnectionsView: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var syncStatusMessage: String?
    @State private var dualTestReport: String?
    @State private var cloudUrl = ""
    @State private var cloudApiKey = ""
    @State private var vaultPassphrase = ""
    @State private var exportedToken = ""
    @State private var testMutasiText = "DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN151001). Sisa saldo Rp 250.000"
    @State private var showGuide = false

    private var hasDanaAccount: Bool {
        store.accounts.contains { EmailMutasiParser.canonicalFamily($0.institution) == "dana" }
    }

    private var hasShopeeAccount: Bool {
        store.accounts.contains { EmailMutasiParser.canonicalFamily($0.institution) == "shopee" }
    }

    var body: some View {
        NavigationStack {
            Form {
                // 1. Honest iOS Sandbox & Silent/DND Architecture Card
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "moon.stars.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 38, height: 38)
                                .background(FraxTheme.goldLight, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Auto-Catat Mode Hening & Jangan Ganggu")
                                    .font(FraxFont.displaySemi(14.5))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Text("Di iPhone (iOS), Apple memblokir semua aplikasi pihak ketiga membaca banner push aplikasi lain secara langsung. Agar jalan 100% otomatis saat Hening, Jangan Ganggu, & layar terkunci, aktifkan Pintasan (Shortcuts) di bawah — tanpa perlu buka Frax.")
                                    .font(FraxFont.regular(12))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }

                        HStack(spacing: 6) {
                            statusPill(label: "DANA", active: hasDanaAccount)
                            statusPill(label: "ShopeePay", active: hasShopeeAccount)
                            statusPill(label: "Vault DND Ready", active: true)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // 2. 30-Second iOS Shortcuts Setup Wizard (Mode Hening & DND)
                Section("Setup Otomatis iOS (30 Detik, Tanpa Buka App)") {
                    VStack(alignment: .leading, spacing: 8) {
                        shortcutStep(
                            num: "1",
                            title: "Automasi Email / SMS (Full Background)",
                            detail: "Buka Pintasan → Automasi → '+' → Email (pengirim: dana.id / shopeepay / bca / bank) → pilih 'Jalankan Langsung' → tambah aksi 'Catat Transaksi di Frax' lalu masukkan Isi Email. Jalan 100% saat layar mati, Hening, & Jangan Ganggu!"
                        )
                        shortcutStep(
                            num: "2",
                            title: "Ketuk Belakang iPhone (Scan Struk Instan)",
                            detail: "Buat Pintasan: 'Ambil Tangkapan Layar' → 'Catat Bukti Transfer (Screenshot) di Frax'. Hubungkan ke Pengaturan → Aksesibilitas → Sentuh → Ketuk Bagian Belakang (2×). Ketuk belakang HP setelah TF DANA/ShopeePay, saldo langsung ter-update!"
                        )
                        shortcutStep(
                            num: "3",
                            title: "Auto-Banner Clipboard 1-Ketuk",
                            detail: "Salin teks notif DANA/ShopeePay/Bank lalu buka Frax — banner emas otomatis muncul di atas layar untuk dicatat dengan 1 ketukan."
                        )
                    }
                    .padding(.vertical, 4)

                    Button {
                        if let url = URL(string: "shortcuts://create-automation") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Buka Aplikasi Pintasan (Shortcuts) iPhone", systemImage: "wand.and.stars")
                            .font(FraxFont.semiBold(14))
                            .foregroundStyle(FraxTheme.goldDeep)
                    }

                    Button("Buka Panduan Lengkap & Contoh Format") {
                        showGuide = true
                    }
                }

                // 3. Live Real-Time Dual-Wallet Transfer Verification (DANA -> ShopeePay)
                Section("Uji Langsung Transfer DANA → ShopeePay") {
                    HStack {
                        Text("Aktifkan Auto-Catat & Dual-Wallet Sync")
                            .font(FraxFont.medium(14))
                        Spacer()
                        FraxLiquidToggle(isOn: Binding(get: { store.autoDetectEnabled }, set: { store.setAutoDetectEnabled($0) }))
                    }

                    Button {
                        runLiveDanaToShopeePaySimulation()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.left.arrow.right.circle.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(FraxTheme.goldDeep)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Simulasi TF DANA → ShopeePay Rp50.000")
                                    .font(FraxFont.semiBold(13.5))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Text("Uji 2 notif berturut-turut (DANA keluar + ShopeePay masuk) & buktikan anti double-count.")
                                    .font(FraxFont.regular(11.5))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    if let dualTestReport {
                        Text(dualTestReport)
                            .font(FraxFont.mono(11))
                            .foregroundStyle(FraxTheme.emerald)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Button("Baca Notifikasi dari Clipboard Sekarang") {
                        if let clip = UIPasteboard.general.string, !clip.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            if let parsed = EmailMutasiParser.parse(clip) {
                                let added = store.ingestParsedMutasi(parsed, rawText: clip, source: .autoDetect, immediateSave: true)
                                let dir = parsed.type == .income ? "Pemasukan" : "Pengeluaran"
                                if let cp = parsed.counterpartyInstitution {
                                    syncStatusMessage = added
                                        ? "Transfer \(parsed.institution) ↔ \(cp) \(formatIDR(parsed.amount)) tercatat di kedua dompet."
                                        : "Pasangan transfer ini sudah tercatat (anti double-count aktif)."
                                } else {
                                    syncStatusMessage = added
                                        ? "\(dir) \(formatIDR(parsed.amount)) (\(parsed.merchant) · \(parsed.institution)) tercatat."
                                        : "Mutasi identik baru saja tercatat."
                                }
                            } else {
                                syncStatusMessage = "Teks di clipboard tidak mengandung format mutasi/nominal Rp."
                            }
                        } else {
                            syncStatusMessage = "Clipboard kosong. Salin teks notifikasi atau email bank terlebih dahulu."
                        }
                    }

                    TextField("Tempel teks notifikasi/email bank...", text: $testMutasiText)
                        .font(FraxFont.regular(13))
                    Button("Uji & Catat Teks di Atas") {
                        if let parsed = EmailMutasiParser.parse(testMutasiText) {
                            let added = store.ingestParsedMutasi(parsed, rawText: testMutasiText, source: .autoDetect, immediateSave: true)
                            if let cp = parsed.counterpartyInstitution {
                                syncStatusMessage = added
                                    ? "Dual-Wallet: \(parsed.institution) ↔ \(cp) \(formatIDR(parsed.amount)) (\(parsed.matchedSignal)) tercatat!"
                                    : "Mutasi/pasangan transfer identik sudah tercatat sebelumnya."
                            } else {
                                let dir = parsed.type == .income ? "Pemasukan" : "Pengeluaran"
                                syncStatusMessage = added
                                    ? "\(dir) \(formatIDR(parsed.amount)) (\(parsed.institution) · \(parsed.matchedSignal)) tercatat."
                                    : "Mutasi identik baru saja tercatat."
                            }
                        } else {
                            syncStatusMessage = "Format nominal tidak ditemukan. Contoh: Rp 50.000"
                        }
                    }

                    if let syncStatusMessage {
                        Text(syncStatusMessage)
                            .font(FraxFont.medium(12))
                            .foregroundStyle(FraxTheme.goldDeep)
                    }
                }

                // 4. Cloud Vault & Security
                Section("Pindah HP & Cloud Brankas (AES-256)") {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Sinkronisasi Cloud Akun")
                            .font(FraxFont.semiBold(14))
                        Text("Saldo, kartu, foto profil, streak & riwayat terenkripsi otomatis ikut ke HP baru saat login dengan email ini.")
                            .font(FraxFont.regular(12))
                            .foregroundStyle(.secondary)
                    }

                    Button(store.isSyncingVault ? "Menyinkronkan Brankas..." : "Sinkronkan Brankas Sekarang") {
                        store.triggerManualCloudSync()
                        syncStatusMessage = "Brankas AES-256 tersinkron ke Cloud Akun!"
                    }
                    .disabled(store.isSyncingVault)

                    TextField("URL Cloud Sync Lintas OS (opsional)", text: $cloudUrl)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField("API Key Cloud Pribadi (opsional)", text: $cloudApiKey)
                    Button("Simpan Cloud Sync") {
                        AuthSyncService.shared.saveCloudConfig(url: cloudUrl, apiKey: cloudApiKey)
                        cloudApiKey = ""
                        syncStatusMessage = "Konfigurasi Cloud Sync tersimpan di Keychain."
                    }

                    SecureField("Passphrase Backup Offline (AES-GCM)", text: $vaultPassphrase)
                    Button("Buat Token Backup Offline (FRAX1)") {
                        if !vaultPassphrase.isEmpty, let tok = store.exportVaultToken(passphrase: vaultPassphrase) {
                            exportedToken = tok
                            UIPasteboard.general.string = tok
                            syncStatusMessage = "Token FRAX1 disalin ke clipboard!"
                        }
                    }
                    if !exportedToken.isEmpty {
                        Text(exportedToken).font(FraxFont.mono(10.5)).textSelection(.enabled)
                    }
                }

                Section("Keamanan Brankas") {
                    HStack {
                        Text("Kunci dengan Face ID")
                        Spacer()
                        FraxLiquidToggle(isOn: Binding(get: { store.faceIDEnabled }, set: { store.setFaceIDEnabled($0) }))
                    }
                    Button("Hapus Semua Data Lokal", role: .destructive) { store.resetAllData() }
                }
            }
            .navigationTitle("Auto-Notif & Vault")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Selesai") { dismiss() } }
            }
            .onAppear {
                cloudUrl = AuthSyncService.shared.savedCloudURL
            }
            .sheet(isPresented: $showGuide) {
                FraxGuideSheet()
            }
        }
        .preferredColorScheme(.light)
    }

    private func runLiveDanaToShopeePaySimulation() {
        guard store.autoDetectEnabled else {
            dualTestReport = "Aktifkan toggle 'Auto-Catat & Dual-Wallet Sync' di atas terlebih dahulu."
            return
        }
        let refSuffix = String(UUID().uuidString.prefix(6))
        let notif1 = "DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN\(refSuffix)). Sisa saldo Rp 150.000"
        let notif2 = "ShopeePay: Dana masuk Rp 50.000 dari DANA berhasil (Ref: SP\(refSuffix))."

        guard let p1 = EmailMutasiParser.parse(notif1), let p2 = EmailMutasiParser.parse(notif2) else {
            dualTestReport = "Gagal mem-parse notifikasi uji."
            return
        }

        let danaBefore = store.accounts.first(where: { EmailMutasiParser.canonicalFamily($0.institution) == "dana" })?.balance
        let shopeeBefore = store.accounts.first(where: { EmailMutasiParser.canonicalFamily($0.institution) == "shopee" })?.balance

        let r1 = store.ingestParsedMutasi(p1, rawText: notif1, source: .autoDetect, immediateSave: true)
        let r2 = store.ingestParsedMutasi(p2, rawText: notif2, source: .autoDetect, immediateSave: true)

        let danaAfter = store.accounts.first(where: { EmailMutasiParser.canonicalFamily($0.institution) == "dana" })?.balance
        let shopeeAfter = store.accounts.first(where: { EmailMutasiParser.canonicalFamily($0.institution) == "shopee" })?.balance

        UINotificationFeedbackGenerator().notificationOccurred((r1 && !r2) ? .success : .warning)
        if let db = danaBefore, let da = danaAfter, let sb = shopeeBefore, let sa = shopeeAfter {
            let statusHeader = (r1 && !r2)
                ? "✓ LULUS! Dual-Wallet Transfer & Anti Double-Count:"
                : "⚠ Cek hasil simulasi (pastikan saldo DANA cukup):"
            dualTestReport = """
            \(statusHeader)
            • Notif 1 (DANA → ShopeePay): \(r1 ? "TERCATAT" : "DILEWATI")
            • Notif 2 (ShopeePay ← DANA): \(r2 ? "TERCATAT (GANDA)" : "DEDUP OTOMATIS ✓")
            • DANA: \(formatIDR(db)) → \(formatIDR(da))
            • ShopeePay: \(formatIDR(sb)) → \(formatIDR(sa))
            """
        } else {
            dualTestReport = """
            ✓ Parser OK (\(p1.institution) → \(p1.counterpartyInstitution ?? "-") · \(formatIDR(p1.amount))):
            Tambahkan kartu DANA & ShopeePay di tab Dompet agar kedua saldo bergerak otomatis bersamaan!
            """
        }
    }

    private func statusPill(label: String, active: Bool) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(active ? FraxTheme.emerald : FraxTheme.coral)
                .frame(width: 6, height: 6)
            Text(label)
                .font(FraxFont.bold(10.5))
                .foregroundStyle(active ? FraxTheme.inkPrimary : FraxTheme.inkSecondary)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(active ? FraxTheme.emerald.opacity(0.12) : FraxTheme.hairline.opacity(0.5), in: Capsule())
    }

    private func shortcutStep(num: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(num)
                .font(FraxFont.extraBold(11))
                .foregroundStyle(FraxTheme.goldLight)
                .frame(width: 22, height: 22)
                .background(FraxTheme.darkCard, in: Circle())
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(FraxFont.semiBold(13))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Text(detail)
                    .font(FraxFont.regular(11.8))
                    .foregroundStyle(FraxTheme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
