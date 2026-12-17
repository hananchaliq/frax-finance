import SwiftUI

struct ConnectionsView: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var apiEndpoint = ""
    @State private var apiToken = ""
    @State private var hmacSecret = ""
    @State private var syncStatusMessage: String?
    @State private var isSyncing = false

    @State private var cloudUrl = ""
    @State private var cloudApiKey = ""
    @State private var vaultPassphrase = ""
    @State private var exportedToken = ""
    @State private var testMutasiText = "BCA: Transfer masuk Rp 1.250.000,00 dari PT Nusantara ke rek ****4821 berhasil (CR)."
    @State private var showGuide = false

    var body: some View {
        NavigationStack {
            Form {
                if let user = store.currentUser {
                    Section("Akun & Brankas Frax") {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(user.displayName).font(.headline)
                                Text(user.email).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Keluar", role: .destructive) {
                                store.logout()
                                dismiss()
                            }
                        }
                    }
                }

                Section("Pindah HP & Cloud Akun Otomatis (AES-256)") {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Sinkronisasi Cloud Akun")
                                .font(.subheadline.weight(.semibold))
                            Text("Saldo, kartu & riwayat terenkripsi otomatis ikut ke HP baru saat kamu login dengan email ini.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Button(store.isSyncingVault ? "Menyinkronkan Brankas..." : "Sinkronkan Brankas ke Cloud Sekarang") {
                        store.triggerManualCloudSync()
                        syncStatusMessage = "Brankas AES-256 tersinkron ke Cloud Akun!"
                    }
                    .disabled(store.isSyncingVault)

                    TextField("URL Cloud Sync Lintas OS (opsional)", text: $cloudUrl)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField("API Key Cloud (Supabase / Custom)", text: $cloudApiKey)
                    Button("Simpan Cloud Sync") {
                        AuthSyncService.shared.saveCloudConfig(url: cloudUrl, apiKey: cloudApiKey)
                        cloudApiKey = ""
                        syncStatusMessage = "Cloud Sync tersimpan di Keychain."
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
                        Text(exportedToken).font(.caption2).textSelection(.enabled)
                    }
                }

                Section("Notifikasi & Email Mutasi") {
                    if let user = store.currentUser {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Email: \(user.email)")
                                .font(.subheadline.weight(.semibold))
                            Text("Terhubung ke Automasi iOS Shortcuts (frax://ingest) atau baca langsung dari teks notifikasi yang disalin.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    HStack {
                        Text("Baca Otomatis Notifikasi & Email")
                        Spacer()
                        FraxLiquidToggle(isOn: $store.autoDetectEnabled)
                    }

                    Button("Baca Notifikasi dari Clipboard Sekarang") {
                        if let clip = UIPasteboard.general.string, !clip.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            if let parsed = EmailMutasiParser.parse(clip) {
                                let added = store.ingestParsedMutasi(parsed, rawText: clip, source: .autoDetect)
                                let dir = parsed.type == .income ? "Pemasukan" : "Pengeluaran"
                                syncStatusMessage = added
                                    ? "\(dir) \(formatIDR(parsed.amount)) (\(parsed.merchant) • \(parsed.institution)) tercatat."
                                    : "Mutasi yang sama baru saja tercatat."
                            } else {
                                syncStatusMessage = "Teks di clipboard tidak mengandung format mutasi/nominal."
                            }
                        } else {
                            syncStatusMessage = "Clipboard kosong. Salin teks notifikasi atau email bank terlebih dahulu."
                        }
                    }

                    Button("Salin URL Automasi (frax://ingest)") {
                        UIPasteboard.general.string = "frax://ingest?source=email&text="
                        syncStatusMessage = "URL Automasi disalin! Tempel di iOS Shortcuts → Automasi Email/Notif."
                    }

                    Button("Buka Panduan Setup Automasi") {
                        showGuide = true
                    }

                    TextField("Tempel teks email/notifikasi bank...", text: $testMutasiText)
                    Button("Uji & Catat Mutasi") {
                        if let parsed = EmailMutasiParser.parse(testMutasiText) {
                            let added = store.ingestParsedMutasi(parsed, rawText: testMutasiText, source: .autoDetect)
                            let dir = parsed.type == .income ? "Pemasukan" : "Pengeluaran"
                            syncStatusMessage = added
                                ? "\(dir) \(formatIDR(parsed.amount)) (\(parsed.institution) • \(parsed.matchedSignal)) tercatat."
                                : "Mutasi identik baru saja tercatat."
                        } else {
                            syncStatusMessage = "Format nominal tidak ditemukan. Contoh: Rp 50.000"
                        }
                    }
                }

                Section("Koneksi API Bank & E-Wallet (HTTPS + HMAC-SHA256)") {
                    TextField("Endpoint API Mutasi (HTTPS)", text: $apiEndpoint)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField(BankAPIConnector.shared.hasAPIToken ? "•••••••• (Tersimpan)" : "Bearer Token", text: $apiToken)
                    SecureField("HMAC-SHA256 Secret", text: $hmacSecret)

                    HStack {
                        Button("Simpan API") {
                            BankAPIConnector.shared.saveCredentials(endpoint: apiEndpoint, bearerToken: apiToken, hmacSecret: hmacSecret)
                            apiToken = ""; hmacSecret = ""
                            syncStatusMessage = "API Keychain tersimpan."
                        }
                        Spacer()
                        Button(isSyncing ? "Menyinkronkan..." : "Sync Sekarang") {
                            isSyncing = true
                            Task {
                                let res = await BankAPIConnector.shared.syncNow(store: store)
                                syncStatusMessage = res.message
                                isSyncing = false
                            }
                        }.disabled(apiEndpoint.isEmpty || isSyncing)
                    }
                    if let syncStatusMessage {
                        Text(syncStatusMessage).font(.caption).foregroundStyle(FraxTheme.gold)
                    }
                }

                Section("Keamanan Biometrik") {
                    HStack {
                        Text("Kunci dengan Face ID")
                        Spacer()
                        FraxLiquidToggle(isOn: Binding(get: { store.faceIDEnabled }, set: { store.setFaceIDEnabled($0) }))
                    }
                    Button("Hapus Semua Data Lokal", role: .destructive) { store.resetAllData() }
                }
            }
            .navigationTitle("Koneksi & Vault")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Selesai") { dismiss() } }
            }
            .onAppear {
                apiEndpoint = BankAPIConnector.shared.savedEndpoint
                cloudUrl = AuthSyncService.shared.savedCloudURL
            }
            .sheet(isPresented: $showGuide) {
                FraxGuideSheet()
            }
        }
    }
}
