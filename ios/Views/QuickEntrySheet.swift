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

/// Frax v7 Finnit-Inspired Kinetic Tambah Transaksi:
/// - Built-in Calculator Keypad (+ − × ÷) with live rolling numeric odometer
/// - Kinetic "Geser untuk simpan" draggable pill with rubber-band spring & haptic lock
/// - Real Pengeluaran / Pemasukan / Transfer (Dari->Ke) / Bayar CC + Voice AI + Apple Vision OCR
struct QuickEntrySheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State var mode: QuickEntryMode = .manual
    @StateObject private var speech = SpeechInputService()

    @State private var txKind: Int = 0 // 0=Pengeluaran, 1=Pemasukan, 2=Transfer, 3=Bayar CC
    @State private var rawExpression: String = ""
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

    private var evaluatedAmount: Double {
        FraxCalculatorKeypad.evaluate(rawExpression)
    }

    private var hasOperator: Bool {
        rawExpression.contains("+") || rawExpression.contains("−") || rawExpression.contains("×") || rawExpression.contains("÷")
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
                // Compact Top Bar
                HStack {
                    Text("Tambah Transaksi")
                        .font(FraxFont.bold(20))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    Spacer()
                    HStack(spacing: 6) {
                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            withAnimation(.snappy(duration: 0.22)) { isToday.toggle() }
                        } label: {
                            Text(isToday ? "Hari Ini" : "Kemarin")
                                .font(FraxFont.semiBold(12))
                                .foregroundStyle(FraxTheme.goldLight)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(FraxTheme.surface, in: Capsule())
                                .overlay(Capsule().stroke(FraxTheme.hairline, lineWidth: 0.75))
                        }
                        .buttonStyle(FraxTactileButtonStyle())

                        FraxGlassCircleButton(icon: "xmark", size: 36, accessibilityLabelText: "Tutup") { dismiss() }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 10)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        // 1. 4 Transaction Type Pills
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Array(txKindLabels.enumerated()), id: \.offset) { idx, label in
                                    let active = txKind == idx
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        withAnimation(.snappy(duration: 0.24)) { txKind = idx }
                                    } label: {
                                        Text(label)
                                            .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                            .foregroundStyle(active ? (idx == 0 ? .white : FraxTheme.obsidian) : FraxTheme.inkSecondary)
                                            .padding(.horizontal, 15)
                                            .padding(.vertical, 8)
                                            .background(active ? (idx == 0 ? FraxTheme.coral : (idx == 1 ? FraxTheme.emerald : FraxTheme.goldLight)) : FraxTheme.surface, in: Capsule())
                                            .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                            .padding(.horizontal, 18)
                        }

                        // 2. Multi-modal Capture Strip (Manual / Suara / Nota OCR / Mutasi)
                        HStack(spacing: 6) {
                            smartCaptureChip(title: "Manual", icon: "keyboard", active: mode == .manual) { mode = .manual }
                            smartCaptureChip(title: speech.isRecording ? "Stop" : "Suara", icon: "mic.fill", active: mode == .voice) {
                                mode = .voice
                                speech.toggleRecording()
                            }
                            PhotosPicker(selection: $scanItem, matching: .images) {
                                HStack(spacing: 4) {
                                    Image(systemName: "camera.fill").font(.system(size: 11, weight: .bold))
                                    Text("OCR").font(FraxFont.semiBold(11))
                                }
                                .foregroundStyle(FraxTheme.goldLight)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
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

                        // 3. Compact Source & Category Row (Finnit-inspired pill selectors!)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(store.accounts) { acc in
                                    let active = selectedAccount?.id == acc.id
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        selectedAccountId = acc.id
                                    } label: {
                                        HStack(spacing: 5) {
                                            Image(systemName: symbolForAccountType(acc.type)).font(.system(size: 11, weight: .semibold))
                                            Text(acc.institution).font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                        }
                                        .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                        .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                            .padding(.horizontal, 18)
                        }

                        if txKind == 2 {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    Text("Ke:").font(FraxFont.semiBold(12)).foregroundStyle(FraxTheme.inkSecondary)
                                    ForEach(store.accounts.filter { $0.id != selectedAccount?.id }) { acc in
                                        let active = targetAccountId == acc.id
                                        Button { targetAccountId = acc.id } label: {
                                            Text(acc.institution)
                                                .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                                .padding(.horizontal, 12).padding(.vertical, 7)
                                                .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    }
                                }
                                .padding(.horizontal, 18)
                            }
                        } else if txKind == 3 && !store.creditCards.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(store.creditCards) { cc in
                                        let active = (selectedCreditCardId ?? store.creditCards.first?.id) == cc.id
                                        Button { selectedCreditCardId = cc.id } label: {
                                            Text("\(cc.cardTitle) ••\(cc.last4)")
                                                .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                                .padding(.horizontal, 12).padding(.vertical, 7)
                                                .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    }
                                }
                                .padding(.horizontal, 18)
                            }
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 7) {
                                    ForEach(store.categories) { cat in
                                        let active = selectedCategory == cat.name
                                        Button {
                                            UISelectionFeedbackGenerator().selectionChanged()
                                            selectedCategory = cat.name
                                        } label: {
                                            HStack(spacing: 5) {
                                                Image(systemName: cat.sfSymbol).font(.system(size: 11, weight: .semibold))
                                                Text(cat.name).font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                            }
                                            .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkSecondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                            .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    }
                                }
                                .padding(.horizontal, 18)
                            }
                        }

                        // Optional compact merchant note input
                        TextField("", text: $merchantNote, prompt: Text("Catatan / nama merchant...").foregroundStyle(FraxTheme.mutedInk))
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.inkPrimary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .fraxGlassCard(cornerRadius: 14)
                            .padding(.horizontal, 18)

                        if mode == .voice {
                            VStack(spacing: 6) {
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
                                .frame(height: 82)
                                .padding(10)
                                .fraxGlassCard(cornerRadius: 16)
                                .padding(.horizontal, 18)
                        }

                        // 4. Finnit-Style Centered Hero Rolling Numeric Odometer
                        VStack(spacing: 4) {
                            Text("IDR")
                                .font(FraxFont.bold(11))
                                .foregroundStyle(accentColorForKind)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 3)
                                .background(accentColorForKind.opacity(0.14), in: Capsule())

                            FraxRollingText(
                                text: formatIDR(evaluatedAmount),
                                font: FraxFont.extraBold(40),
                                color: FraxTheme.inkPrimary
                            )
                            .minimumScaleFactor(0.58)
                            .lineLimit(1)

                            if hasOperator {
                                Text(rawExpression)
                                    .font(FraxFont.medium(12))
                                    .monospacedDigit()
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)

                        if let statusMsg {
                            Text(statusMsg).font(FraxFont.medium(12)).foregroundStyle(FraxTheme.coral).padding(.horizontal, 18)
                        }
                    }
                }

                // 5. Built-In Calculator Keypad + Kinetic "Geser untuk simpan" Pill
                VStack(spacing: 12) {
                    if mode == .manual {
                        FraxCalculatorKeypad(rawExpression: $rawExpression)
                    }

                    FraxSlideToSaveButton(
                        title: "Geser untuk simpan",
                        accentColor: accentColorForKind,
                        enabled: mode != .manual || evaluatedAmount > 0,
                        onConfirm: saveTransaction
                    )
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .background(FraxTheme.canvas)
            }
        }
        .onAppear {
            selectedAccountId = store.accounts.first?.id
            targetAccountId = store.accounts.dropFirst().first?.id
            selectedCreditCardId = store.creditCards.first?.id
            if ProcessInfo.processInfo.arguments.contains("-UITestQuickEntry") && rawExpression.isEmpty {
                rawExpression = "125000"
            }
        }
        .onDisappear { speech.stopRecording() }
        .sheet(item: $pendingConfirmation, onDismiss: { dismiss() }) { item in
            ConfirmTransactionSheet(merchant: item.merchant, amount: item.amount, type: item.type, category: item.category, accountId: item.accountId, source: item.source, noteText: item.noteText)
        }
    }

    private func smartCaptureChip(title: String, icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 11, weight: .bold))
                Text(title).font(FraxFont.semiBold(11))
            }
            .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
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
        let amt = evaluatedAmount
        guard let accId = selectedAccount?.id, amt > 0 else {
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
