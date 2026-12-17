import PhotosUI
import SwiftUI
import UIKit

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

/// Frax v14.0 Catat Transaksi — Video 1 Exact Two-Tone Obsidian/White Calculator Sheet + 1-Tap `Tempel` Mutasi Auto-Parser!
/// - Upper 30% Deep Obsidian Stage: Keluar/Masuk/Transfer/Bayar CC + Voice AI + OCR Nota + 1-Tap `Tempel` Clipboard Pill + Live Rp Odometer!
/// - Lower 60% Crisp Pure White Sheet: Ergonomic asymmetric calculator keypad + tall 24K Champagne Gold `Simpan` button!
struct QuickEntrySheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State var mode: QuickEntryMode = .manual
    @StateObject private var speech = SpeechInputService()

    @State private var txKind: Int = 0 // 0=Keluar, 1=Masuk, 2=Transfer, 3=Bayar CC
    @State private var rawExpression: String = ""
    @State private var merchantNote: String = ""
    @State private var selectedAccountId: UUID?
    @State private var targetAccountId: UUID?
    @State private var selectedCreditCardId: UUID?
    @State private var selectedCategory: String = "Makanan"
    @State private var isToday: Bool = true
    @State private var scanItem: PhotosPickerItem?
    @State private var statusMsg: String?
    @State private var statusIsSuccess: Bool = false
    @State private var pasteText: String = ""
    @State private var pendingConfirmation: PendingConfirmation?

    private let txKindLabels = ["Keluar", "Masuk", "Transfer", "Bayar CC"]
    private let ops = ["+", "−", "×", "÷"]

    private var selectedAccount: WalletAccount? {
        store.accounts.first(where: { $0.id == selectedAccountId }) ?? store.accounts.first
    }

    private var evaluatedAmount: Double {
        FraxCalculatorKeypad.evaluate(rawExpression)
    }

    private var hasOperator: Bool {
        rawExpression.contains("+") || rawExpression.contains("−") || rawExpression.contains("×") || rawExpression.contains("÷")
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(hex: "0E1015").ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: - UPPER DEEP OBSIDIAN STAGE
                VStack(spacing: 12) {
                    // Top Bar: Close + Title + Voice AI & Receipt OCR Icons
                    HStack(spacing: 10) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(Color.white.opacity(0.10), in: Circle())
                        }
                        .buttonStyle(FraxTactileButtonStyle())

                        Spacer()

                        Text("Catat transaksi")
                            .font(FraxFont.bold(16))
                            .foregroundStyle(.white)

                        Spacer()

                        HStack(spacing: 8) {
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                mode = (mode == .voice) ? .manual : .voice
                                speech.toggleRecording()
                            } label: {
                                Image(systemName: speech.isRecording ? "waveform" : "mic.fill")
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundStyle(speech.isRecording ? FraxTheme.obsidian : FraxTheme.goldLight)
                                    .frame(width: 34, height: 34)
                                    .background(speech.isRecording ? FraxTheme.goldLight : Color.white.opacity(0.10), in: Circle())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                            .accessibilityLabel("Catat dengan Suara")

                            PhotosPicker(selection: $scanItem, matching: .images) {
                                Image(systemName: "doc.viewfinder")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(Color.white.opacity(0.10), in: Circle())
                            }
                            .accessibilityLabel("Scan Nota OCR")
                            .onChange(of: scanItem) { _, newItem in
                                Task {
                                    guard let data = try? await newItem?.loadTransferable(type: Data.self),
                                          let ocrText = await ReceiptOCRService.extractText(from: data) else {
                                        statusIsSuccess = false
                                        statusMsg = "Teks nota tidak terbaca."; return
                                    }
                                    if let parsed = EmailMutasiParser.parse(ocrText), let accId = selectedAccount?.id {
                                        pendingConfirmation = PendingConfirmation(merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: parsed.category, accountId: accId, source: .ocr, noteText: "OCR: \(ocrText.prefix(60))")
                                    } else {
                                        statusIsSuccess = false
                                        statusMsg = "OCR terbaca, nominal Rp tidak ditemukan."
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)

                    // 4-Mode Dark Segmented Capsule (Keluar | Masuk | Transfer | Bayar CC)
                    HStack(spacing: 4) {
                        ForEach(Array(txKindLabels.enumerated()), id: \.offset) { idx, label in
                            let active = txKind == idx
                            Button {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.snappy(duration: 0.22)) { txKind = idx }
                            } label: {
                                Text(label)
                                    .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                    .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.68))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8.5)
                                    .background(active ? Color.white : Color.clear, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(4)
                    .background(Color.white.opacity(0.08), in: Capsule())
                    .padding(.horizontal, 18)

                    // Hero Amount Display + 1-Tap `Tempel` Clipboard Notification Parser (Exact Video 1 00:28!)
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Jumlah")
                                .font(FraxFont.medium(12.5))
                                .foregroundStyle(Color.white.opacity(0.54))

                            Spacer()

                            // 1-Tap Tempel Mutasi / Notifikasi dari Clipboard!
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                handleSmartClipboardPaste()
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "doc.on.clipboard")
                                        .font(.system(size: 11, weight: .semibold))
                                    Text("Tempel")
                                        .font(FraxFont.semiBold(12))
                                }
                                .foregroundStyle(FraxTheme.goldLight)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5.5)
                                .background(Color.white.opacity(0.09), in: Capsule())
                                .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.32), lineWidth: 0.7))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }

                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            FraxRollingText(
                                text: formatIDR(evaluatedAmount),
                                font: FraxFont.bold(40),
                                color: .white
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.55)

                            Spacer(minLength: 0)
                        }

                        if hasOperator {
                            Text("= \(rawExpression)")
                                .font(FraxFont.medium(12.5))
                                .monospacedDigit()
                                .foregroundStyle(FraxTheme.goldLight.opacity(0.85))
                        }

                        if mode == .voice {
                            HStack(spacing: 8) {
                                Image(systemName: "waveform")
                                    .foregroundStyle(FraxTheme.goldLight)
                                Text(speech.transcript.isEmpty ? (speech.isRecording ? "Mendengarkan... cth: \"kopi 35 ribu\"" : "Ketuk ikon mic untuk berbicara") : "\"\(speech.transcript)\"")
                                    .font(FraxFont.medium(12))
                                    .foregroundStyle(Color.white.opacity(0.86))
                                    .lineLimit(2)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        } else if mode == .paste {
                            VStack(alignment: .leading, spacing: 6) {
                                TextEditor(text: $pasteText)
                                    .scrollContentBackground(.hidden)
                                    .font(FraxFont.regular(12.5))
                                    .foregroundStyle(.white)
                                    .frame(height: 62)
                                    .padding(8)
                                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                HStack {
                                    Text("Tempel SMS / notifikasi bank di atas")
                                        .font(FraxFont.regular(11))
                                        .foregroundStyle(Color.white.opacity(0.50))
                                    Spacer()
                                    Button("Tutup") { mode = .manual }
                                        .font(FraxFont.semiBold(11.5))
                                        .foregroundStyle(FraxTheme.goldLight)
                                }
                            }
                        }

                        if let statusMsg {
                            Text(statusMsg)
                                .font(FraxFont.medium(11.5))
                                .foregroundStyle(statusIsSuccess ? FraxTheme.emeraldBright : FraxTheme.coralBright)
                                .lineLimit(2)
                        }
                    }
                    .padding(.horizontal, 18)

                    // Compact Merchant Note + Date Pill Row
                    HStack(spacing: 8) {
                        HStack(spacing: 7) {
                            Image(systemName: "text.alignleft")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.white.opacity(0.45))
                            TextField("", text: $merchantNote, prompt: Text("Catatan / nama merchant...").foregroundStyle(Color.white.opacity(0.40)))
                                .font(FraxFont.medium(13))
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9.5)
                        .background(Color.white.opacity(0.08), in: Capsule())

                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            withAnimation(.snappy(duration: 0.2)) { isToday.toggle() }
                        } label: {
                            Text(isToday ? "Hari ini" : "Kemarin")
                                .font(FraxFont.semiBold(12))
                                .foregroundStyle(FraxTheme.goldLight)
                                .padding(.horizontal, 13)
                                .padding(.vertical, 9.5)
                                .background(Color.white.opacity(0.08), in: Capsule())
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }
                    .padding(.horizontal, 18)

                    // Source Wallet Horizontal Pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 7) {
                            ForEach(store.accounts) { acc in
                                let active = selectedAccount?.id == acc.id
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    selectedAccountId = acc.id
                                } label: {
                                    HStack(spacing: 5) {
                                        Circle()
                                            .fill(Color(hex: acc.startHex))
                                            .frame(width: 8, height: 8)
                                        Text(acc.institution)
                                            .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                    }
                                    .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.82))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7.5)
                                    .background(active ? FraxTheme.goldLight : Color.white.opacity(0.09), in: Capsule())
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    // Contextual Row: Target Wallet (Transfer) OR Credit Card (Bayar CC) OR Categories!
                    if txKind == 2 {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 7) {
                                Text("Ke:")
                                    .font(FraxFont.semiBold(12))
                                    .foregroundStyle(Color.white.opacity(0.55))
                                ForEach(store.accounts.filter { $0.id != selectedAccount?.id }) { acc in
                                    let active = (targetAccountId ?? store.accounts.first(where: { $0.id != selectedAccount?.id })?.id) == acc.id
                                    Button { targetAccountId = acc.id } label: {
                                        Text(acc.institution)
                                            .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                            .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.80))
                                            .padding(.horizontal, 12).padding(.vertical, 7)
                                            .background(active ? Color.white : Color.white.opacity(0.09), in: Capsule())
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    } else if txKind == 3 && !store.creditCards.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 7) {
                                ForEach(store.creditCards) { cc in
                                    let active = (selectedCreditCardId ?? store.creditCards.first?.id) == cc.id
                                    Button { selectedCreditCardId = cc.id } label: {
                                        Text("\(cc.cardTitle) ••\(cc.last4)")
                                            .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                            .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.80))
                                            .padding(.horizontal, 12).padding(.vertical, 7)
                                            .background(active ? Color.white : Color.white.opacity(0.09), in: Capsule())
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
                                            Image(systemName: cat.sfSymbol)
                                                .font(.system(size: 11, weight: .semibold))
                                            Text(cat.name)
                                                .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                        }
                                        .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.76))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(active ? Color.white : Color.white.opacity(0.09), in: Capsule())
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    }
                }
                .padding(.bottom, 14)

                Spacer(minLength: 0)

                // MARK: - LOWER PURE WHITE CALCULATOR DECK (Video 1 00:28 Exact Ergonomics!)
                VStack(spacing: 10) {
                    // Compact Arithmetic Operator Row (+ − × ÷ C)
                    HStack(spacing: 8) {
                        ForEach(ops, id: \.self) { op in
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                appendOperator(op)
                            } label: {
                                Text(op)
                                    .font(FraxFont.bold(17))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            rawExpression = ""
                        } label: {
                            Text("C")
                                .font(FraxFont.bold(14))
                                .foregroundStyle(FraxTheme.coral)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(FraxTheme.coral.opacity(0.09), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }

                    // Asymmetric 4-Column Keypad with Tall 24K Champagne Gold `Simpan` Column!
                    HStack(spacing: 8) {
                        // Left 3 Digit Columns (4 rows)
                        VStack(spacing: 8) {
                            digitRow(["1", "2", "3"])
                            digitRow(["4", "5", "6"])
                            digitRow(["7", "8", "9"])
                            digitRow(["000", "0", "00"])
                        }
                        .frame(maxWidth: .infinity)

                        // Right Action Column: Backspace + Tall 24K Gold `Simpan`!
                        VStack(spacing: 8) {
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                if !rawExpression.isEmpty { rawExpression.removeLast() }
                            } label: {
                                Image(systemName: "delete.left.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .frame(width: 82, height: 52)
                                    .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                            .accessibilityLabel("Hapus digit")

                            Button {
                                saveTransaction()
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 20, weight: .bold))
                                    Text("Simpan")
                                        .font(FraxFont.bold(14))
                                }
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 82)
                                .frame(height: 172) // spans exact height of 3 digit rows + 2 gaps (52*3 + 16)
                                .background(
                                    (evaluatedAmount > 0 || mode == .voice || mode == .paste)
                                        ? FraxTheme.goldLight
                                        : FraxTheme.goldLight.opacity(0.45),
                                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                                )
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 18)
                .background(
                    Color.white
                        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 26, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 26, style: .continuous))
                        .ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            selectedAccountId = store.accounts.first?.id
            targetAccountId = store.accounts.dropFirst().first?.id
            selectedCreditCardId = store.creditCards.first?.id
            if ProcessInfo.processInfo.arguments.contains("-UITestQuickEntry") && rawExpression.isEmpty {
                rawExpression = "125000"
                merchantNote = "Kopi Kenangan"
            }
        }
        .onDisappear { speech.stopRecording() }
        .sheet(item: $pendingConfirmation, onDismiss: { dismiss() }) { item in
            ConfirmTransactionSheet(merchant: item.merchant, amount: item.amount, type: item.type, category: item.category, accountId: item.accountId, source: item.source, noteText: item.noteText)
                .preferredColorScheme(.light)
        }
    }

    private func digitRow(_ keys: [String]) -> some View {
        HStack(spacing: 8) {
            ForEach(keys, id: \.self) { key in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    handleKey(key)
                } label: {
                    Text(key)
                        .font(FraxFont.bold(key.count > 1 ? 16 : 21))
                        .monospacedDigit()
                        .foregroundStyle(FraxTheme.inkPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                }
                .buttonStyle(FraxTactileButtonStyle())
            }
        }
    }

    private func appendOperator(_ op: String) {
        guard !rawExpression.isEmpty else { return }
        if let last = rawExpression.last, ops.contains(String(last)) {
            rawExpression.removeLast()
        }
        rawExpression.append(op)
    }

    private func handleKey(_ key: String) {
        if rawExpression == "0" && key != "000" && key != "00" {
            rawExpression = key
            return
        }
        if rawExpression.count < 16 {
            rawExpression.append(key)
        }
    }

    /// 1-Tap Clipboard Auto-Parser (Video 1 `Tempel` Pill!)
    private func handleSmartClipboardPaste() {
        let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !clip.isEmpty, let parsed = EmailMutasiParser.parse(clip) {
            rawExpression = String(Int(parsed.amount))
            txKind = parsed.type == .income ? 1 : 0
            merchantNote = parsed.merchant
            selectedCategory = parsed.category
            if let matchedAcc = store.accounts.first(where: { $0.institution.localizedCaseInsensitiveContains(parsed.institution) }) {
                selectedAccountId = matchedAcc.id
            }
            statusIsSuccess = true
            statusMsg = "Terdeteksi otomatis: \(parsed.merchant) · \(formatIDR(parsed.amount))"
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else if !clip.isEmpty, let numeric = Double(clip.filter(\.isNumber)), numeric > 0 {
            rawExpression = String(Int(numeric))
            statusIsSuccess = true
            statusMsg = "Nominal ditempel dari clipboard."
        } else {
            // Toggle manual paste editor if clipboard has no notification text
            withAnimation(.snappy(duration: 0.22)) {
                mode = (mode == .paste) ? .manual : .paste
            }
            statusIsSuccess = false
            statusMsg = clip.isEmpty ? "Clipboard kosong — tempel teks mutasi manual di kotak atas." : "Format mutasi belum terbaca otomatis."
        }
    }

    private func saveTransaction() {
        let txDate = isToday ? Date() : (Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date())
        if mode == .voice, let parsed = SpeechInputService.parseSpokenTransaction(speech.transcript), let accId = selectedAccount?.id {
            store.addTransaction(accountId: accId, merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: selectedCategory, source: .voice, note: speech.transcript, date: txDate)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            dismiss(); return
        }
        if mode == .paste, let parsed = EmailMutasiParser.parse(pasteText) {
            store.ingestParsedMutasi(parsed, rawText: pasteText, source: .autoDetect)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            dismiss(); return
        }
        let amt = evaluatedAmount
        guard let accId = selectedAccount?.id, amt > 0 else {
            statusIsSuccess = false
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
