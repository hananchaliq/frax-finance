import PhotosUI
import SwiftUI

enum QuickEntryMode: String, CaseIterable {
    case manual = "Manual"
    case voice = "Suara"
    case scan = "Nota"
    case paste = "Mutasi"
}

struct PendingConfirmation: Identifiable {
    let id = UUID()
    let merchant: String
    let amount: Double
    let type: TransactionType
    let category: String
    let accountId: UUID
    let source: TransactionSource
    let noteText: String
}

/// Exact Savvr "Tambah Transaksi" Liquid Glass Modal (savvr_08.png) + Voice AI & Receipt OCR!
struct QuickEntrySheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State var mode: QuickEntryMode = .manual
    @StateObject private var speech = SpeechInputService()

    @State private var txKind: Int = 0 // 0=Pengeluaran, 1=Pemasukan, 2=Transfer, 3=Bayar CC
    @State private var sourceSegment: Int = 0 // 0=Dompet, 1=Kartu Kredit
    @State private var amountText: String = ""
    @State private var merchantNote: String = ""
    @State private var selectedAccountId: UUID?
    @State private var targetAccountId: UUID?
    @State private var selectedCategory: String = "Makanan"
    @State private var isToday: Bool = true
    @State private var scanItem: PhotosPickerItem?
    @State private var statusMsg: String?
    @State private var pasteText: String = ""
    @State private var pendingConfirmation: PendingConfirmation?

    private let txKindLabels = ["Pengeluaran", "Pemasukan", "Transfer", "Bayar CC"]

    private var selectedAccount: WalletAccount? {
        store.accounts.first(where: { $0.id == selectedAccountId }) ?? store.accounts.first
    }

    private var accentColorForKind: Color {
        switch txKind {
        case 0: return FraxTheme.coral
        case 1: return FraxTheme.emerald
        default: return FraxTheme.goldLight
        }
    }

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header: "Tambah Transaksi" + Circular Glass 'X'
                HStack {
                    Text("Tambah Transaksi")
                        .font(FraxFont.bold(22))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    Spacer()
                    FraxGlassCircleButton(icon: "xmark", size: 36) { dismiss() }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 12)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Exact Savvr 4 Type Pills: Pengeluaran (Red) | Pemasukan | Transfer | Bayar CC
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Array(txKindLabels.enumerated()), id: \.offset) { idx, label in
                                    let active = txKind == idx
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) { txKind = idx }
                                    } label: {
                                        Text(label)
                                            .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                            .foregroundStyle(active ? (idx == 0 ? .white : FraxTheme.obsidian) : FraxTheme.inkSecondary)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(active ? (idx == 0 ? FraxTheme.coral : (idx == 1 ? FraxTheme.emerald : FraxTheme.goldLight)) : Color(hex: "1B1E24"), in: Capsule())
                                            .overlay(Capsule().stroke(Color.white.opacity(active ? 0.25 : 0.1), lineWidth: 0.8))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 18)
                        }

                        // Smart Input Bar: Manual | Asisten Suara | Foto Nota OCR | Tempel Mutasi
                        HStack(spacing: 8) {
                            smartCaptureChip(title: "Manual", icon: "keyboard", active: mode == .manual) { mode = .manual }
                            smartCaptureChip(title: speech.isRecording ? "Stop" : "Suara", icon: "mic.fill", active: mode == .voice) {
                                mode = .voice
                                speech.toggleRecording()
                            }
                            PhotosPicker(selection: $scanItem, matching: .images) {
                                HStack(spacing: 5) {
                                    Image(systemName: "camera.fill").font(.system(size: 11, weight: .bold))
                                    Text("Nota OCR").font(FraxFont.semiBold(11))
                                }
                                .foregroundStyle(FraxTheme.goldLight)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(FraxTheme.gold.opacity(0.14), in: Capsule())
                                .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.32), lineWidth: 0.8))
                            }
                            .onChange(of: scanItem) { _, newItem in
                                Task {
                                    guard let data = try? await newItem?.loadTransferable(type: Data.self),
                                          let ocrText = await ReceiptOCRService.extractText(from: data) else {
                                        statusMsg = "Teks nota tidak terbaca."; return
                                    }
                                    if let parsed = EmailMutasiParser.parse(ocrText), let accId = selectedAccount?.id {
                                        pendingConfirmation = PendingConfirmation(merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: parsed.category, accountId: accId, source: .ocr, noteText: "OCR: \(ocrText.prefix(60))")
                                    } else { statusMsg = "OCR terbaca, nominal Rp tidak ditemukan." }
                                }
                            }
                            smartCaptureChip(title: "Mutasi", icon: "doc.on.clipboard", active: mode == .paste) { mode = .paste }
                        }
                        .padding(.horizontal, 18)

                        if mode == .voice {
                            VStack(spacing: 8) {
                                Text(speech.isRecording ? "Mendengarkan... ucapkan mis. \"kopi 35 ribu\"" : "Ketuk tombol Suara untuk mulai berbicara")
                                    .font(FraxFont.medium(12))
                                    .foregroundStyle(FraxTheme.goldLight)
                                if !speech.transcript.isEmpty {
                                    Text("\"\(speech.transcript)\"")
                                        .font(FraxFont.bold(14))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .fraxGlassCard(cornerRadius: 16)
                            .padding(.horizontal, 18)
                        } else if mode == .paste {
                            TextEditor(text: $pasteText)
                                .scrollContentBackground(.hidden)
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .frame(height: 90)
                                .padding(10)
                                .fraxGlassCard(cornerRadius: 16)
                                .padding(.horizontal, 18)
                        }

                        // Exact Savvr Giant "Jumlah Rp 0" Liquid Glass Card
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Jumlah")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(accentColorForKind)
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text("Rp")
                                    .font(FraxFont.bold(24))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                TextField("", text: $amountText, prompt: Text("0").foregroundStyle(FraxTheme.inkSecondary.opacity(0.6)))
                                    .font(FraxFont.extraBold(34))
                                    .monospacedDigit()
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(FraxTheme.inkPrimary)
                            }
                        }
                        .padding(18)
                        .fraxGlassCard(cornerRadius: 20)
                        .padding(.horizontal, 18)

                        // Exact Savvr "Dompet | Kartu Kredit" Segmented Switch
                        FraxGlassSegmentedControl(items: ["Dompet", "Kartu Kredit"], selectedIndex: $sourceSegment)
                            .padding(.horizontal, 18)

                        // Exact Savvr Dompet Pills + Selected Account Card
                        VStack(alignment: .leading, spacing: 10) {
                            Text(sourceSegment == 0 ? "Dompet" : "Kartu Kredit")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .padding(.horizontal, 18)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(store.accounts) { acc in
                                        let active = selectedAccount?.id == acc.id
                                        Button {
                                            selectedAccountId = acc.id
                                        } label: {
                                            HStack(spacing: 6) {
                                                Text(acc.type == .bank ? "🏛️" : "📱")
                                                    .font(.system(size: 13))
                                                Text(acc.institution)
                                                    .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                                    .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                            }
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 10)
                                            .background(active ? FraxTheme.goldLight : Color(hex: "1B1E24"), in: Capsule())
                                            .overlay(Capsule().stroke(Color.white.opacity(active ? 0.35 : 0.1), lineWidth: 0.8))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 18)
                            }

                            if let acc = selectedAccount {
                                HStack(spacing: 12) {
                                    Text(acc.type == .bank ? "🏛️" : "📱")
                                        .font(.system(size: 18))
                                        .frame(width: 42, height: 42)
                                        .background(Color.white.opacity(0.08), in: Circle())
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(acc.institution)
                                            .font(FraxFont.bold(15))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text(formatCompactIDR(acc.balance, masked: store.hideBalances))
                                            .font(FraxFont.medium(12))
                                            .monospacedDigit()
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                }
                                .padding(14)
                                .fraxGlassCard(cornerRadius: 18)
                                .padding(.horizontal, 18)
                            }
                        }

                        // Exact Savvr Kategori Chips
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Kategori")
                                    .font(FraxFont.medium(13))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                Spacer()
                                Text("+ Tambah Kategori")
                                    .font(FraxFont.bold(12))
                                    .foregroundStyle(FraxTheme.goldLight)
                            }
                            .padding(.horizontal, 18)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(store.categories.prefix(8)) { cat in
                                        let active = selectedCategory == cat.name
                                        Button {
                                            selectedCategory = cat.name
                                        } label: {
                                            HStack(spacing: 6) {
                                                Text(cat.emoji).font(.system(size: 13))
                                                Text(cat.name)
                                                    .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                                    .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                            }
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 10)
                                            .background(active ? FraxTheme.goldLight : Color(hex: "1B1E24"), in: Capsule())
                                            .overlay(Capsule().stroke(Color.white.opacity(active ? 0.35 : 0.1), lineWidth: 0.8))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 18)
                            }

                            TextField("", text: $merchantNote, prompt: Text("Catatan / Nama Merchant (opsional)").foregroundStyle(FraxTheme.inkSecondary))
                                .font(FraxFont.medium(14))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .padding(14)
                                .fraxGlassCard(cornerRadius: 16)
                                .padding(.horizontal, 18)
                        }

                        // Exact Savvr "Tanggal" Hari Ini | Kemarin + Date/Time Badges
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Tanggal")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(FraxTheme.inkSecondary)
                            HStack(spacing: 8) {
                                dateChip(title: "Hari Ini", active: isToday) { isToday = true }
                                dateChip(title: "Kemarin", active: !isToday) { isToday = false }
                                Spacer()
                                Text(Date().formatted(date: .abbreviated, time: .shortened))
                                    .font(FraxFont.medium(12))
                                    .monospacedDigit()
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color(hex: "1B1E24"), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                        }
                        .padding(.horizontal, 18)

                        if let statusMsg {
                            Text(statusMsg)
                                .font(FraxFont.medium(12))
                                .foregroundStyle(FraxTheme.coral)
                                .padding(.horizontal, 18)
                        }
                    }
                    .padding(.bottom, 24)
                }

                // Fixed Gold Save CTA
                Button {
                    saveTransaction()
                } label: {
                    Text("Simpan Transaksi")
                        .font(FraxFont.bold(16))
                        .foregroundStyle(FraxTheme.obsidian)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(LinearGradient(colors: [FraxTheme.goldGlow, FraxTheme.goldLight], startPoint: .leading, endPoint: .trailing), in: Capsule())
                        .shadow(color: FraxTheme.goldLight.opacity(0.35), radius: 10, y: 4)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(Color(hex: "0E1014").opacity(0.95))
            }
        }
        .onAppear {
            selectedAccountId = store.accounts.first?.id
            targetAccountId = store.accounts.dropFirst().first?.id
        }
        .onDisappear { speech.stopRecording() }
        .sheet(item: $pendingConfirmation, onDismiss: { dismiss() }) { item in
            ConfirmTransactionSheet(merchant: item.merchant, amount: item.amount, type: item.type, category: item.category, accountId: item.accountId, source: item.source, noteText: item.noteText)
        }
    }

    private func smartCaptureChip(title: String, icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 11, weight: .bold))
                Text(title).font(FraxFont.semiBold(11))
            }
            .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(active ? FraxTheme.goldLight : Color(hex: "1B1E24"), in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.1), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private func dateChip(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(active ? FraxTheme.goldLight : Color(hex: "1B1E24"), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func saveTransaction() {
        if mode == .voice, let parsed = SpeechInputService.parseSpokenTransaction(speech.transcript), let accId = selectedAccount?.id {
            store.addTransaction(accountId: accId, merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: selectedCategory, source: .voice, note: speech.transcript)
            dismiss(); return
        }
        if mode == .paste, let parsed = EmailMutasiParser.parse(pasteText) {
            store.ingestParsedMutasi(parsed, rawText: pasteText, source: .autoDetect)
            dismiss(); return
        }
        guard let accId = selectedAccount?.id, let amt = Double(amountText.filter(\.isNumber)), amt > 0 else {
            statusMsg = "Masukkan nominal transaksi lebih dari Rp0."
            return
        }
        if txKind == 2, let toId = targetAccountId ?? store.accounts.first(where: { $0.id != accId })?.id {
            store.transferFunds(from: accId, to: toId, amount: amt)
        } else if txKind == 3, let firstCC = store.creditCards.first {
            store.payCreditCard(cardId: firstCC.id, fromAccountId: accId, amount: amt)
        } else {
            let type: TransactionType = txKind == 1 ? .income : .expense
            store.addTransaction(accountId: accId, merchant: merchantNote.isEmpty ? selectedCategory : merchantNote, amount: amt, type: type, category: selectedCategory, source: .manual)
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}
