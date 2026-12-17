import SwiftUI

/// Dedicated Complete Illustrated Step-by-Step Guide Menu (60% Pearl / 30% Obsidian / 20% 24K Gold)
/// Includes Interactive Live Email/Notification Accuracy Tester & 1-Tap iOS Shortcuts Automation URL!
struct FraxGuideSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    enum GuideTopic: String, CaseIterable, Identifiable {
        case all = "Semua"
        case cards = "Kartu 3D"
        case autoSync = "Email & Notif"
        case account = "Akun Aman"
        var id: String { rawValue }
    }

    @State private var selectedTopic: GuideTopic = .all
    @State private var copiedBanner: String?
    @State private var sampleInput: String = "DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN9021). Sisa saldo Rp 250.000"
    @State private var parsedPreview: ParsedMutasi?

    private let shortcutURL = "frax://ingest?source=email&text="

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        // 30% Deep Obsidian Hero Guide Banner
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                Image(systemName: "book.pages.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .frame(width: 40, height: 40)
                                    .background(FraxTheme.goldLight, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Panduan Lengkap Frax")
                                        .font(FraxFont.bold(19))
                                        .foregroundStyle(FraxTheme.darkInkPrimary)
                                    Text("Langkah rinci agar semua fitur bekerja 100% akurat")
                                        .font(FraxFont.regular(12))
                                        .foregroundStyle(FraxTheme.darkInkSecondary)
                                }
                            }

                            HStack(spacing: 8) {
                                heroChip(icon: "building.columns.fill", text: "\(ALL_ACCOUNT_PRESETS.count) Bank Resmi")
                                heroChip(icon: "paintpalette.fill", text: "\(FraxCardDesignCatalog.allDesigns.count) Desain")
                                heroChip(icon: "checkmark.shield.fill", text: "AES-256")
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(18)
                        .fraxDarkCard(cornerRadius: 22)
                        .padding(.horizontal, 18)
                        .padding(.top, 6)

                        // Filter Chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(GuideTopic.allCases) { topic in
                                    let active = selectedTopic == topic
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        withAnimation(.snappy(duration: 0.22)) { selectedTopic = topic }
                                    } label: {
                                        Text(topic.rawValue)
                                            .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                            .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                            .padding(.horizontal, 15)
                                            .padding(.vertical, 8)
                                            .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: Capsule())
                                            .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.8))
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                            .padding(.horizontal, 18)
                        }

                        if let copiedBanner {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(FraxTheme.emerald)
                                Text(copiedBanner).font(FraxFont.semiBold(12)).foregroundStyle(FraxTheme.inkPrimary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(FraxTheme.emerald.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .padding(.horizontal, 18)
                        }

                        // GUIDE 1: Tambah Bank & Cari Cepat
                        if selectedTopic == .all || selectedTopic == .cards {
                            guideSectionCard(
                                number: "01",
                                title: "Cara Tambah & Cari 59+ Bank Resmi",
                                icon: "magnifyingglass.circle.fill",
                                steps: [
                                    "Buka tab Dompet lalu ketuk tombol '+' berwarna emas di pojok kanan atas.",
                                    "Gunakan kolom Pencarian Cepat di halaman Tambah Kartu — ketik nama bank (mis. BCA, Bank NTT, Mandiri, Jago, ShopeePay) atau corak (Tenun, Batik, Carbon).",
                                    "Di Slot Gaya & Corak Kartu, kamu bebas memilih dari \(FraxCardDesignCatalog.allDesigns.count) desain atau upload foto kartu asli dari galeri tanpa terikat jenis akun.",
                                    "Isi Saldo Awal — format angka otomatis berubah menjadi formula Rupiah (contoh: Rp 5.250.000), lalu tekan Simpan."
                                ]
                            )

                            // GUIDE 2: Kartu 3D Interaktif, Balik Grafik, Edit & Hapus
                            guideSectionCard(
                                number: "02",
                                title: "Kartu 3D Bertumpuk, Grafik Belakang & Edit",
                                icon: "square.stack.3d.up.fill",
                                steps: [
                                    "Semua kartu tersusun rapat 3D di Dompet sambil tetap menampilkan nama bank, jenis kartu, dan saldo di celah atas tiap kartu.",
                                    "Ketuk kartu mana saja (termasuk kartu paling belakang) agar meluncur maju menjadi pop-up 3D mengambang.",
                                    "Ketuk kartu 1× lagi saat mengambang untuk membaliknya 180° dan melihat grafik Pemasukan vs Pengeluaran 7 hari khusus kartu tersebut.",
                                    "Untuk mengubah saldo/nama atau menghapus kartu, tekan tombol 'Edit & Hapus' di bawah kartu mengambang. Ketuk area gelap di luar kartu untuk mengembalikannya ke tumpukan."
                                ]
                            )
                        }

                        // GUIDE 3: Baca Otomatis Email & Notifikasi Akurat
                        if selectedTopic == .all || selectedTopic == .autoSync {
                            guideSectionCard(
                                number: "03",
                                title: "Auto-Catat Jalan di Mode Hening & DND",
                                icon: "moon.stars.fill",
                                steps: [
                                    "iOS memblokir app membaca banner push app lain secara langsung — jadi gunakan Pintasan (Shortcuts) bawaan iPhone agar jalan 100% di background tanpa buka Frax (tetap mencatat saat layar terkunci, Hening, & Jangan Ganggu!).",
                                    "Opsi 1 (Otomatis Email/SMS): Buka Pintasan → Automasi → '+' → Email / Pesan → isi pengirim (DANA / ShopeePay / BCA / Mandiri) → pilih 'Jalankan Langsung' → tambah aksi 'Catat Transaksi di Frax' lalu isi dengan Isi Email/Pesan.",
                                    "Opsi 2 (Ketuk Belakang Struk): Buat Pintasan 'Ambil Tangkapan Layar' → 'Catat Bukti Transfer (Screenshot) di Frax', lalu pasang di Pengaturan → Aksesibilitas → Sentuh → Ketuk Bagian Belakang 2×.",
                                    "Transfer lintas dompet (mis. DANA → ShopeePay Rp50.000) otomatis memotong saldo DANA & menambah saldo ShopeePay sekaligus, dengan proteksi anti double-count saat notifikasi kedua masuk."
                                ],
                                actionTitle: "Buka Aplikasi Pintasan (Shortcuts)",
                                actionIcon: "wand.and.stars"
                            ) {
                                if let url = URL(string: "shortcuts://create-automation") {
                                    UIApplication.shared.open(url)
                                }
                                UIPasteboard.general.string = shortcutURL
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                                withAnimation { copiedBanner = "Membuka Shortcuts! Pilih aksi 'Catat Transaksi di Frax' dan 'Jalankan Langsung'." }
                            }

                            // Interactive Live Mutasi Accuracy Tester
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "waveform.path.ecg")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(FraxTheme.goldLight)
                                    Text("Uji Akurasi Pembacaan Notif / Email")
                                        .font(FraxFont.bold(14))
                                        .foregroundStyle(FraxTheme.darkInkPrimary)
                                }

                                // Realistic Bank & E-Wallet Format Quick Presets
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 7) {
                                        sampleChip("DANA → ShopeePay") {
                                            sampleInput = "DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN9021). Sisa saldo Rp 250.000"
                                            parsedPreview = EmailMutasiParser.parse(sampleInput)
                                        }
                                        sampleChip("ShopeePay ← DANA") {
                                            sampleInput = "ShopeePay: Dana masuk Rp 50.000 dari DANA berhasil."
                                            parsedPreview = EmailMutasiParser.parse(sampleInput)
                                        }
                                        sampleChip("BCA Masuk (CR)") {
                                            sampleInput = "BCA: Transfer masuk Rp 1.250.000,00 dari PT Nusantara ke rek ****4821 berhasil (CR)."
                                            parsedPreview = EmailMutasiParser.parse(sampleInput)
                                        }
                                        sampleChip("Mandiri QRIS") {
                                            sampleInput = "Livin' by Mandiri: Pembayaran QRIS di Kopi Kenangan sebesar Rp 45.000,00 berhasil (DB)."
                                            parsedPreview = EmailMutasiParser.parse(sampleInput)
                                        }
                                        sampleChip("Kartu Kredit") {
                                            sampleInput = "BCA Kartu Kredit ****8842: Pembayaran berhasil di Tokopedia IDR 850,000.00."
                                            parsedPreview = EmailMutasiParser.parse(sampleInput)
                                        }
                                    }
                                }

                                Text(sampleInput)
                                    .font(FraxFont.regular(11.5))
                                    .foregroundStyle(FraxTheme.darkInkSecondary)
                                    .padding(11)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                if let p = parsedPreview ?? EmailMutasiParser.parse(sampleInput) {
                                    HStack(spacing: 10) {
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(p.type == .income ? "PEMASUKAN" : "PENGELUARAN")
                                                .font(FraxFont.extraBold(10))
                                                .foregroundStyle(p.type == .income ? FraxTheme.emeraldBright : FraxTheme.coralBright)
                                            Text(formatIDR(p.amount))
                                                .font(FraxFont.bold(17))
                                                .monospacedDigit()
                                                .foregroundStyle(FraxTheme.darkInkPrimary)
                                            Text(p.counterpartyInstitution != nil ? "\(p.institution) ↔ \(p.counterpartyInstitution!) • \(p.matchedSignal)" : "\(p.institution) • \(p.merchant) • \(p.matchedSignal)")
                                                .font(FraxFont.regular(10.5))
                                                .foregroundStyle(FraxTheme.darkInkSecondary)
                                                .lineLimit(2)
                                        }
                                        Spacer()
                                        Text("\(Int(p.confidence * 100))%")
                                            .font(FraxFont.extraBold(14))
                                            .monospacedDigit()
                                            .foregroundStyle(FraxTheme.obsidian)
                                            .padding(.horizontal, 11)
                                            .padding(.vertical, 7)
                                            .background(FraxTheme.goldLight, in: Capsule())
                                    }
                                    .padding(12)
                                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                            }
                            .padding(16)
                            .fraxDarkCard(cornerRadius: 20)
                            .padding(.horizontal, 18)
                        }

                        // GUIDE 4: Aman Logout & Pindah HP
                        if selectedTopic == .all || selectedTopic == .account {
                            guideSectionCard(
                                number: "04",
                                title: "Logout & Pindah HP Tanpa Hilang Data",
                                icon: "lock.icloud.fill",
                                steps: [
                                    "Setiap kali kamu menambah/mengedit kartu atau menekan Keluar (Logout), Frax langsung menyimpan salinan terenkripsi AES-256-GCM ke 3 lapis sekaligus: penyimpanan lokal perangkat, folder Documents terenkripsi, dan iCloud Akun.",
                                    "Saat login ulang di HP yang sama atau HP baru dengan email & sandi akunmu, semua kartu, desain, saldo, dan riwayat langsung muncul utuh tanpa mengulang onboarding.",
                                    "Untuk pindah lintas sistem (iOS ↔ Android), kamu juga bisa memakai URL Cloud Sync HTTPS atau Token Offline FRAX1 di menu Koneksi."
                                ]
                            )
                        }
                    }
                    .padding(.bottom, 36)
                }
            }
            .navigationTitle("Panduan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Selesai") { dismiss() }
                        .font(FraxFont.semiBold(15))
                        .foregroundStyle(FraxTheme.goldDeep)
                }
            }
            .onAppear {
                parsedPreview = EmailMutasiParser.parse(sampleInput)
            }
        }
        .preferredColorScheme(.light)
    }

    private func heroChip(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10, weight: .bold))
            Text(text).font(FraxFont.bold(10.5))
        }
        .foregroundStyle(FraxTheme.goldLight)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(FraxTheme.goldLight.opacity(0.14), in: Capsule())
    }

    private func sampleChip(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            UISelectionFeedbackGenerator().selectionChanged()
            action()
        } label: {
            Text(title)
                .font(FraxFont.bold(11))
                .foregroundStyle(FraxTheme.goldLight)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(FraxTheme.darkCardElevated, in: Capsule())
                .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.32), lineWidth: 0.75))
        }
        .buttonStyle(FraxTactileButtonStyle())
    }

    private func guideSectionCard(
        number: String,
        title: String,
        icon: String,
        steps: [String],
        actionTitle: String? = nil,
        actionIcon: String? = nil,
        action: (() -> Void)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Text(number)
                    .font(FraxFont.extraBold(12))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.goldLight)
                    .frame(width: 30, height: 30)
                    .background(FraxTheme.darkCard, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                Text(title)
                    .font(FraxFont.bold(15))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(FraxTheme.goldDeep)
            }

            VStack(alignment: .leading, spacing: 9) {
                ForEach(Array(steps.enumerated()), id: \.offset) { idx, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(idx + 1)")
                            .font(FraxFont.bold(10.5))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.goldDeep)
                            .frame(width: 20, height: 20)
                            .background(FraxTheme.goldLight.opacity(0.28), in: Circle())
                            .padding(.top, 1)

                        Text(step)
                            .font(FraxFont.regular(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            if let actionTitle, let actionIcon, let action {
                Button(action: action) {
                    Label(actionTitle, systemImage: actionIcon)
                        .font(FraxFont.bold(12.5))
                        .foregroundStyle(FraxTheme.goldLight)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(FraxTheme.darkCard, in: Capsule())
                }
                .buttonStyle(FraxTactileButtonStyle())
                .padding(.top, 4)
            }
        }
        .padding(16)
        .fraxGlassCard(cornerRadius: 20)
        .padding(.horizontal, 18)
    }
}
