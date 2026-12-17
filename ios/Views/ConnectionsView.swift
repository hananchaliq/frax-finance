import SwiftUI

/// Frax v15.0 Privacy-First Auto-Catat Notifikasi & Cloud Vault
/// - ZERO sensitive bank API keys, bank passwords, or bank OAuth credentials!
/// - Pure transparent Notification / Email Mutasi Reader + iOS Shortcuts Automation + AES-256 Encrypted Account Sync!
struct ConnectionsView: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var syncStatusMessage: String?
    @State private var cloudUrl = ""
    @State private var cloudApiKey = ""
    @State private var vaultPassphrase = ""
    @State private var exportedToken = ""
    @State private var testMutasiText = "BCA: Transfer masuk Rp 1.250.000,00 dari PT Nusantara ke rek ****4821 berhasil (CR)."
    @State private var showGuide = false

    var body: some View {
        NavigationStack {
            Form {
                // Privacy-First Guarantee Banner
                Section {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(FraxTheme.emerald)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("100% Tanpa Password & API Bank")
                                .font(FraxFont.displaySemi(14.5))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("Frax tidak pernah meminta login m-banking, PIN bank, atau kredensial sensitif. Pencatatan otomatis bekerja murni lewat teks notifikasi, email mutasi, atau tempel clipboard.")
                                .font(FraxFont.regular(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Auto-Catat Notifikasi & Email Mutasi") {
                    HStack {
                        Text("Baca Otomatis Notifikasi & Email")
                            .font(FraxFont.medium(14.5))
                        Spacer()
                        FraxLiquidToggle(isOn: $store.autoDetectEnabled)
                    }

                    Button("Baca Notifikasi dari Clipboard Sekarang") {
                        if let clip = UIPasteboard.general.string, !clip.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            if let parsed = EmailMutasiParser.parse(clip) {
                                let added = store.ingestParsedMutasi(parsed, rawText: clip, source: .autoDetect)
                                let dir = parsed.type == .income ? "Pemasukan" : "Pengeluaran"
                                syncStatusMessage = added
                                    ? "\(dir) \(formatIDR(parsed.amount)) (\(parsed.merchant) · \(parsed.institution)) tercatat."
                                    : "Mutasi yang sama baru saja tercatat."
                            } else {
                                syncStatusMessage = "Teks di clipboard tidak mengandung format mutasi/nominal."
                            }
                        } else {
                            syncStatusMessage = "Clipboard kosong. Salin teks notifikasi atau email bank terlebih dahulu."
                        }
                    }

                    Button("Salin URL Automasi iOS Shortcuts (frax://ingest)") {
                        UIPasteboard.general.string = "frax://ingest?source=notif&text="
                        syncStatusMessage = "URL Automasi disalin! Tempel di iOS Shortcuts → Automasi Notifikasi/Email."
                    }

                    Button("Buka Panduan Setup Automasi") {
                        showGuide = true
                    }

                    TextField("Tempel teks notifikasi/email bank...", text: $testMutasiText)
                        .font(FraxFont.regular(13.5))
                    Button("Uji & Catat Mutasi") {
                        if let parsed = EmailMutasiParser.parse(testMutasiText) {
                            let added = store.ingestParsedMutasi(parsed, rawText: testMutasiText, source: .autoDetect)
                            let dir = parsed.type == .income ? "Pemasukan" : "Pengeluaran"
                            syncStatusMessage = added
                                ? "\(dir) \(formatIDR(parsed.amount)) (\(parsed.institution) · \(parsed.matchedSignal)) tercatat."
                                : "Mutasi identik baru saja tercatat."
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
}
