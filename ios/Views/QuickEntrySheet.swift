import PhotosUI
import SwiftUI

enum QuickEntryMode: String, CaseIterable {
    case manual = "Manual"
    case voice = "Asisten Suara"
    case scan = "Foto Nota"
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

struct QuickEntrySheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State var mode: QuickEntryMode = .manual

    @StateObject private var speech = SpeechInputService()
    @State private var txType: TransactionType = .expense
    @State private var merchant: String = ""
    @State private var category: String = "Makan & Minum"
    @State private var amountDisplay: String = "0"
    @State private var selectedAccountId: UUID?
    @State private var scanItem: PhotosPickerItem?
    @State private var scanStatus: String?
    @State private var pasteText: String = ""
    @State private var pasteError: String?
    @State private var pendingConfirmation: PendingConfirmation?

    private let categories = ["Makan & Minum", "Transportasi", "Belanja", "Listrik & Air", "Langganan AI", "Gaji Pokok"]
    private let keys: [[String]] = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["000", "0", "⌫"]]

    private var selectedAccount: WalletAccount? {
        store.accounts.first(where: { $0.id == selectedAccountId }) ?? store.accounts.first
    }

    private var projectedBalance: Double {
        let base = selectedAccount?.balance ?? 0
        let amount = Double(amountDisplay) ?? 0
        return txType == .income ? base + amount : max(0, base - amount)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Mode", selection: $mode) {
                    ForEach(QuickEntryMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                switch mode {
                case .manual: manualSection
                case .voice: voiceSection
                case .scan: scanSection
                case .paste: pasteSection
                }
            }
            .padding(.top, 6)
            .navigationTitle("Catat Frax")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { selectedAccountId = store.accounts.first?.id }
            .onDisappear { speech.stopRecording() }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Tutup") { dismiss() } }
            }
            .sheet(item: $pendingConfirmation, onDismiss: { dismiss() }) { item in
                ConfirmTransactionSheet(merchant: item.merchant, amount: item.amount, type: item.type, category: item.category, accountId: item.accountId, source: item.source, noteText: item.noteText)
            }
        }
    }

    private var manualSection: some View {
        VStack(spacing: 12) {
            Picker("Tipe", selection: $txType) {
                Text("Pengeluaran").tag(TransactionType.expense)
                Text("Pemasukan").tag(TransactionType.income)
            }.pickerStyle(.segmented).padding(.horizontal)

            Text(formatIDR(Double(amountDisplay) ?? 0))
                .font(.system(size: 36, weight: .bold, design: .rounded)).monospacedDigit()
                .foregroundStyle(txType == .income ? FraxTheme.emerald : FraxTheme.coral)

            HStack(spacing: 8) {
                ForEach([10_000, 20_000, 50_000, 100_000], id: \.self) { inc in
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        amountDisplay = String(Int(Double(amountDisplay) ?? 0) + inc)
                    } label: {
                        Text("+\(inc / 1000)rb").font(.caption.weight(.semibold))
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(FraxTheme.pearl, in: Capsule())
                    }.buttonStyle(.plain)
                }
            }.padding(.horizontal)

            HStack(spacing: 10) {
                Menu {
                    ForEach(store.accounts) { acc in Button(acc.institution) { selectedAccountId = acc.id } }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedAccount?.institution ?? "Pilih Akun").font(.subheadline.weight(.semibold)).lineLimit(1)
                        Text("Jadi \(formatIDR(projectedBalance))").font(.caption2).foregroundStyle(txType == .income ? FraxTheme.emerald : FraxTheme.coral)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }.buttonStyle(.plain)

                Menu {
                    ForEach(categories, id: \.self) { cat in Button(cat) { category = cat } }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(category).font(.subheadline.weight(.semibold)).lineLimit(1)
                        Text("Kategori").font(.caption2).foregroundStyle(.secondary)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }.buttonStyle(.plain)
            }.padding(.horizontal)

            TextField("Catatan / Nama Merchant", text: $merchant)
                .padding(12).background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 14, style: .continuous)).padding(.horizontal)

            VStack(spacing: 8) {
                ForEach(keys, id: \.self) { row in
                    HStack(spacing: 8) {
                        ForEach(row, id: \.self) { key in
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                handleKey(key)
                            } label: {
                                Text(key).font(.title3.weight(.semibold))
                                    .frame(maxWidth: .infinity).frame(height: 46)
                                    .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }.padding(.horizontal)

            Button {
                guard let accId = selectedAccount?.id, let amt = Double(amountDisplay), amt > 0 else { return }
                store.addTransaction(accountId: accId, merchant: merchant.isEmpty ? category : merchant, amount: amt, type: txType, category: category, source: .manual)
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                dismiss()
            } label: {
                Text("Simpan Transaksi").font(.headline).foregroundStyle(FraxTheme.obsidian)
                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(FraxTheme.goldLight, in: Capsule())
            }
            .buttonStyle(.plain).padding(.horizontal)
            .disabled((Double(amountDisplay) ?? 0) <= 0 || store.accounts.isEmpty)
        }
    }

    private var voiceSection: some View {
        VStack(spacing: 20) {
            Spacer()
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                speech.toggleRecording()
            } label: {
                Image(systemName: speech.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                    .font(.system(size: 78))
                    .foregroundStyle(speech.isRecording ? FraxTheme.coral : FraxTheme.gold)
            }
            Text(speech.isRecording ? "Mendengarkan... (cth: \"kopi 35 ribu\")" : "Asisten Suara Frax — ketuk & bicara")
                .font(.subheadline).foregroundStyle(.secondary)
            if !speech.transcript.isEmpty {
                Text("\"\(speech.transcript)\"").font(.headline).padding().background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 16))
            }
            if let err = speech.errorMessage { Text(err).font(.caption).foregroundStyle(.red) }
            Spacer()
            Button {
                if let parsed = SpeechInputService.parseSpokenTransaction(speech.transcript), let accId = selectedAccount?.id {
                    pendingConfirmation = PendingConfirmation(merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: parsed.type == .income ? "Gaji Pokok" : "Makan & Minum", accountId: accId, source: .voice, noteText: "Input suara: \"\(speech.transcript)\"")
                }
            } label: {
                Text("Lanjut ke Konfirmasi").font(.headline).foregroundStyle(FraxTheme.obsidian)
                    .frame(maxWidth: .infinity).padding(.vertical, 14).background(FraxTheme.goldLight, in: Capsule())
            }
            .buttonStyle(.plain).padding(.horizontal)
            .disabled(SpeechInputService.parseSpokenTransaction(speech.transcript) == nil || store.accounts.isEmpty)
        }.padding(.bottom, 20)
    }

    private var scanSection: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "doc.viewfinder.fill").font(.system(size: 64)).foregroundStyle(FraxTheme.gold)
            Text("Foto Nota Pembelian / Bukti Transfer").font(.headline)
            Text("Apple Vision OCR mengekstrak nominal pemasukan/pengeluaran & merchant secara otomatis.").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal, 32)
            if let scanStatus { Text(scanStatus).font(.caption).foregroundStyle(.orange) }
            PhotosPicker(selection: $scanItem, matching: .images) {
                Label("Pilih Foto Nota / Screenshot", systemImage: "photo.on.rectangle")
                    .font(.headline).foregroundStyle(FraxTheme.obsidian)
                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(FraxTheme.goldLight, in: Capsule())
            }
            .padding(.horizontal)
            .onChange(of: scanItem) { _, newItem in
                Task {
                    guard let data = try? await newItem?.loadTransferable(type: Data.self),
                          let ocrText = await ReceiptOCRService.extractText(from: data) else {
                        scanStatus = "Teks nota tidak terbaca."; return
                    }
                    if let parsed = EmailMutasiParser.parse(ocrText), let accId = selectedAccount?.id {
                        pendingConfirmation = PendingConfirmation(merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: parsed.category, accountId: accId, source: .ocr, noteText: "Foto Nota: \(ocrText.prefix(80))")
                    } else { scanStatus = "OCR terbaca, nominal Rp/IDR belum ditemukan." }
                }
            }
            Spacer()
        }
    }

    private var pasteSection: some View {
        VStack(spacing: 14) {
            TextEditor(text: $pasteText).frame(height: 150).padding(8).background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 16)).padding(.horizontal)
            if let pasteError { Text(pasteError).font(.caption).foregroundStyle(.red) }
            Spacer()
            Button {
                if let parsed = EmailMutasiParser.parse(pasteText), let accId = selectedAccount?.id {
                    pendingConfirmation = PendingConfirmation(merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: parsed.category, accountId: accId, source: .autoDetect, noteText: "Auto-Parse: \(pasteText.prefix(80))")
                } else { pasteError = "Nominal Rp/IDR tidak ditemukan." }
            } label: {
                Text("Parse & Konfirmasi").font(.headline).foregroundStyle(FraxTheme.obsidian)
                    .frame(maxWidth: .infinity).padding(.vertical, 14).background(FraxTheme.goldLight, in: Capsule())
            }
            .buttonStyle(.plain).padding(.horizontal)
        }.padding(.bottom, 20)
    }

    private func handleKey(_ key: String) {
        if key == "⌫" { amountDisplay = amountDisplay.count > 1 ? String(amountDisplay.dropLast()) : "0" }
        else if key == "000" { if amountDisplay != "0" && amountDisplay.count < 10 { amountDisplay += "000" } }
        else { amountDisplay = amountDisplay == "0" ? key : (amountDisplay.count < 12 ? amountDisplay + key : amountDisplay) }
    }
}
