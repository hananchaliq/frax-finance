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

/// Complete Multi-Modal Tambah Transaksi (Pengeluaran / Pemasukan / Transfer Dari->Ke / Bayar CC + Voice AI + Apple Vision OCR)
/// Zero emojis — 100% vector SF Symbols & accessible hit targets.
struct QuickEntrySheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State var mode: QuickEntryMode = .manual
    @StateObject private var speech = SpeechInputService()

    @State private var txKind: Int = 0 // 0=Pengeluaran, 1=Pemasukan, 2=Transfer, 3=Bayar CC
    @State private var amountText: String = ""
    @State private var merchantNote: String = ""
    @State private var selectedAccountId: UUID?
    @State private var targetAccountId: UUID?
    @State private var selectedCreditCardId: UUID?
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
                HStack {
                    Text("Tambah Transaksi")
                        .font(FraxFont.bold(22))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    Spacer()
                    FraxGlassCircleButton(icon: "xmark", size: 36, accessibilityLabelText: "Tutup") { dismiss() }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 12)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Array(txKindLabels.enumerated()), id: \.offset) { idx, label in
                                    let active = txKind == idx
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        withAnimation(.easeOut(duration: 0.2)) { txKind = idx }
                                    } label: {
                                        Text(label)
                                            .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                            .foregroundStyle(active ? (idx == 0 ? .white : FraxTheme.obsidian) : FraxTheme.inkSecondary)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(active ? (idx == 0 ? FraxTheme.coral : (idx == 1 ? FraxTheme.emerald : FraxTheme.goldLight)) : FraxTheme.surface, in: Capsule())
                                            .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                            .padding(.horizontal, 18)
                        }

                        // Multi-modal Capture Strip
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
                                .background(FraxTheme.surface, in: Capsule())
                                .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.32), lineWidth: 0.75))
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
                                Text(speech.isRecording ? "Mendengarkan... ucapkan mis. \"kopi 35 ribu\"" : "Ketuk Suara untuk mulai berbicara")
                                    .font(FraxFont.medium(12))
                                    .foregroundStyle(FraxTheme.goldLight)
                                if !speech.transcript.isEmpty {
                                    Text("\"\(speech.transcript)\"").font(FraxFont.bold(14)).foregroundStyle(FraxTheme.inkPrimary)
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
                                .frame(height: 88)
                                .padding(10)
                                .fraxGlassCard(cornerRadius: 16)
                                .padding(.horizontal, 18)
                        }

                        // Giant Jumlah Card
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Jumlah")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(accentColorForKind)
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text("Rp").font(FraxFont.bold(24)).foregroundStyle(FraxTheme.inkSecondary)
                                TextField("", text: $amountText, prompt: Text("0").foregroundStyle(FraxTheme.mutedInk))
                                    .font(FraxFont.extraBold(34))
                                    .monospacedDigit()
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(FraxTheme.inkPrimary)
                            }
                        }
                        .padding(18)
                        .fraxGlassCard(cornerRadius: 20)
                        .padding(.horizontal, 18)

                        // Source Wallet Selector (Vector SF Symbols, ZERO emojis!)
                        VStack(alignment: .leading, spacing: 10) {
                            Text(txKind == 2 ? "Dari Dompet" : "Sumber Dana")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .padding(.horizontal, 18)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(store.accounts) { acc in
                                        let active = selectedAccount?.id == acc.id
                                        Button { selectedAccountId = acc.id } label: {
                                            HStack(spacing: 6) {
                                                Image(systemName: symbolForAccountType(acc.type)).font(.system(size: 12, weight: .semibold))
                                                Text(acc.institution).font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                            }
                                            .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 10)
                                            .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                            .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    }
                                }
                                .padding(.horizontal, 18)
                            }
                        }

                        // Real Destination Wallet Picker for Transfer
                        if txKind == 2 {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Ke Dompet Tujuan")
                                    .font(FraxFont.medium(13))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .padding(.horizontal, 18)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(store.accounts.filter { $0.id != selectedAccount?.id }) { acc in
                                            let active = targetAccountId == acc.id
                                            Button { targetAccountId = acc.id } label: {
                                                HStack(spacing: 6) {
                                                    Image(systemName: symbolForAccountType(acc.type)).font(.system(size: 12, weight: .semibold))
                                                    Text(acc.institution).font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                                }
                                                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 10)
                                                .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                                .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                            }
                                            .buttonStyle(FraxTactileButtonStyle())
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }
                            }
                        }

                        // Real Credit Card Picker for Bayar CC
                        if txKind == 3 && !store.creditCards.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Pilih Kartu Kredit")
                                    .font(FraxFont.medium(13))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .padding(.horizontal, 18)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(store.creditCards) { cc in
                                            let active = (selectedCreditCardId ?? store.creditCards.first?.id) == cc.id
                                            Button { selectedCreditCardId = cc.id } label: {
                                                HStack(spacing: 6) {
                                                    Image(systemName: "creditcard.fill").font(.system(size: 12, weight: .semibold))
                                                    Text("\(cc.cardTitle) • \(formatCompactIDR(cc.usedAmount))").font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                                }
                                                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 10)
                                                .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                                .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                            }
                                            .buttonStyle(FraxTactileButtonStyle())
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }
                            }
                        }

                        // Category Selector (Vector SF Symbols!)
                        if txKind < 2 {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Kategori")
                                    .font(FraxFont.medium(13))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .padding(.horizontal, 18)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(store.categories) { cat in
                                            let active = selectedCategory == cat.name
                                            Button { selectedCategory = cat.name } label: {
                                                HStack(spacing: 6) {
                                                    Image(systemName: cat.sfSymbol).font(.system(size: 12, weight: .semibold))
                                                    Text(cat.name).font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                                }
                                                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 10)
                                                .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                                .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                            }
                                            .buttonStyle(FraxTactileButtonStyle())
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }

                                TextField("", text: $merchantNote, prompt: Text("Catatan / Nama Merchant (opsional)").foregroundStyle(FraxTheme.inkSecondary))
                                    .font(FraxFont.medium(14))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .padding(14)
                                    .fraxGlassCard(cornerRadius: 14)
                                    .padding(.horizontal, 18)
                            }
                        }

                        // Date Selector
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Tanggal").font(FraxFont.medium(13)).foregroundStyle(FraxTheme.inkSecondary)
                            HStack(spacing: 8) {
                                dateChip(title: "Hari Ini", active: isToday) { isToday = true }
                                dateChip(title: "Kemarin", active: !isToday) { isToday = false }
                                Spacer()
                                let chosenDate = isToday ? Date() : (Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date())
                                Text(chosenDate.formatted(date: .abbreviated, time: .shortened))
                                    .font(FraxFont.medium(12))
                                    .monospacedDigit()
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }
                        }
                        .padding(.horizontal, 18)

                        if let statusMsg {
                            Text(statusMsg).font(FraxFont.medium(12)).foregroundStyle(FraxTheme.coral).padding(.horizontal, 18)
                        }
                    }
                    .padding(.bottom, 24)
                }

                Button(action: saveTransaction) {
                    Text("Simpan Transaksi")
                        .font(FraxFont.bold(16))
                        .foregroundStyle(FraxTheme.obsidian)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(FraxTheme.goldLight, in: Capsule())
                }
                .buttonStyle(FraxTactileButtonStyle())
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(FraxTheme.canvas)
            }
        }
        .onAppear {
            selectedAccountId = store.accounts.first?.id
            targetAccountId = store.accounts.dropFirst().first?.id
            selectedCreditCardId = store.creditCards.first?.id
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
            .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
            .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
        }
        .buttonStyle(FraxTactileButtonStyle())
    }

    private func dateChip(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
        }
        .buttonStyle(FraxTactileButtonStyle())
    }

    private func saveTransaction() {
        let txDate = isToday ? Date() : (Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date())
        if mode == .voice, let parsed = SpeechInputService.parseSpokenTransaction(speech.transcript), let accId = selectedAccount?.id {
            store.addTransaction(accountId: accId, merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: selectedCategory, source: .voice, note: speech.transcript, date: txDate)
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
            store.transferFunds(from: accId, to: toId, amount: amt, date: txDate)
        } else if txKind == 3, let ccId = selectedCreditCardId ?? store.creditCards.first?.id {
            store.payCreditCard(cardId: ccId, fromAccountId: accId, amount: amt)
        } else {
            let type: TransactionType = txKind == 1 ? .income : .expense
            store.addTransaction(accountId: accId, merchant: merchantNote.isEmpty ? selectedCategory : merchantNote, amount: amt, type: type, category: selectedCategory, source: .manual, date: txDate)
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}
