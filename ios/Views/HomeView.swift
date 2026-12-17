import SwiftUI
import UIKit

/// Frax v15.0 Original Editorial Beranda — Elevated Beyond Reference!
/// - Minimalist Interactive TIME-ONLY Greeting (ZERO Weather UI — crisp, calm, quiet luxury!)
/// - Real Uploadable Profile Photo Avatar + TikTok-Style 120fps Animated Streak Flame Pill (`🔥 14 · Lv.4`)!
/// - Aurora 3-Font Editorial Pairing (Bricolage Grotesque Display + Plus Jakarta Sans UI + JetBrains Mono Figures)
/// - Cashflow Pulse Ratio Bar + 3 Signature Actions (+ Catat, Transfer, Tempel) + Compact Bento Metrics + Pure White Aktivitas Sheet!
struct HomeView: View {
    @EnvironmentObject var store: FraxStore

    var onOpenSearch: () -> Void
    var onOpenNotifications: () -> Void
    var onOpenSettings: () -> Void
    var onOpenLaporan: () -> Void
    var onOpenAssets: () -> Void
    var onOpenQuickEntry: () -> Void = {}

    @State private var greetingIndex: Int = 0
    @State private var selectedTx: FinanceTransaction?
    @State private var txFilterKind: Int = 0 // 0=Semua, 1=Keluar, 2=Masuk
    @State private var showStreakSheet: Bool = false

    private var firstName: String {
        let raw = (store.currentUser?.displayName ?? "Member").trimmingCharacters(in: .whitespacesAndNewlines)
        return raw.split(separator: " ").first.map(String.init) ?? "Member"
    }

    /// Minimalist, Elegant, Interactive Time-of-Day Greeting ONLY (Zero Weather!)
    private var timeGreetingTitle: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 4..<11: return "Selamat pagi, \(firstName)"
        case 11..<15: return "Selamat siang, \(firstName)"
        case 15..<19: return "Selamat sore, \(firstName)"
        default: return "Selamat malam, \(firstName)"
        }
    }

    private var timeGreetingNotes: [String] {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 4..<11:
            return [
                "Mulai hari dengan kendali penuh atas arus kasmu.",
                "Batas aman hari ini \(formatCompactIDR(store.dailySafeToSpend, masked: store.hideBalances)).",
                "Catat transaksi pertamamu hari ini untuk menjaga streak."
            ]
        case 11..<15:
            return [
                "Tetap tenang di tengah aktivitas siangmu.",
                "Rasio tabungan bulan ini berada di \(store.savingsRatePercent)%.",
                "Cek pengeluaran siang agar ritme anggaran tetap stabil."
            ]
        case 15..<19:
            return [
                "Sore yang tepat untuk meninjau ringkasan hari ini.",
                "Ketahanan dana daruratmu mencapai \(store.runwayDays) hari.",
                "Salin notifikasi bank lalu ketuk Tempel untuk catat instan."
            ]
        default:
            return [
                "Tutup hari dengan brankas yang rapi dan terukur.",
                "Kekayaan bersih tercatat \(formatCompactIDR(store.netWorth, masked: store.hideBalances)).",
                "Semua transaksi & kartu tersinkron aman di akunmu."
            ]
        }
    }

    private var filteredRecentTx: [FinanceTransaction] {
        store.transactions.filter { tx in
            switch txFilterKind {
            case 1: return tx.type == .expense
            case 2: return tx.type == .income
            default: return true
            }
        }
    }

    private var inflowRatio: Double {
        let total = store.totalIncome + store.totalExpense
        guard total > 0 else { return 0.5 }
        return min(0.92, max(0.08, store.totalIncome / total))
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "0C0E13").ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // MARK: - TOP 30% FRAX OBSIDIAN EDITORIAL STAGE
                    VStack(alignment: .leading, spacing: 15) {
                        // 1. Editorial Header: Profile Photo Avatar + Minimalist Interactive Time Greeting + Animated Streak Pill!
                        HStack(alignment: .center, spacing: 11) {
                            Button(action: onOpenSettings) {
                                FraxProfileAvatarView(
                                    displayName: store.currentUser?.displayName ?? "F",
                                    photoData: store.profilePhotoData,
                                    size: 40,
                                    showGoldRing: true
                                )
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                            .accessibilityLabel("Profil & Foto")

                            VStack(alignment: .leading, spacing: 2) {
                                Text(timeGreetingTitle)
                                    .font(FraxFont.displaySemi(16))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Text(timeGreetingNotes[greetingIndex % timeGreetingNotes.count])
                                    .font(FraxFont.regular(11.5))
                                    .foregroundStyle(Color.white.opacity(0.50))
                                    .lineLimit(1)
                                    .id("time_note_\(greetingIndex)")
                                    .transition(.opacity)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                withAnimation(.snappy(duration: 0.24)) {
                                    greetingIndex = (greetingIndex + 1) % timeGreetingNotes.count
                                }
                            }

                            Spacer(minLength: 4)

                            // Original TikTok-Style Animated Frax Streak Flame Pill (`🔥 14 · Lv.4`)!
                            FraxStreakHeaderPill(streak: store.streak) {
                                showStreakSheet = true
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)

                        // 2. Silky 60/120fps Live Financial Ticker Ribbon
                        FraxMarketTickerBar()

                        // 3. Signature Aurora Editorial Balance + Cashflow Pulse Bar
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .center) {
                                Text("TOTAL SALDO LIKUID")
                                    .font(FraxFont.mono(10))
                                    .tracking(1.1)
                                    .foregroundStyle(Color.white.opacity(0.46))

                                Spacer()

                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    store.toggleHideBalances()
                                } label: {
                                    Image(systemName: store.hideBalances ? "eye.slash" : "eye")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(Color.white.opacity(0.68))
                                        .frame(width: 30, height: 30)
                                        .background(Color.white.opacity(0.07), in: Circle())
                                }
                                .buttonStyle(FraxTactileButtonStyle())

                                Button(action: onOpenNotifications) {
                                    Image(systemName: "calendar")
                                        .font(.system(size: 13.5, weight: .medium))
                                        .foregroundStyle(FraxTheme.goldLight)
                                        .frame(width: 30, height: 30)
                                        .background(Color.white.opacity(0.07), in: Circle())
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }

                            FraxSplitBalanceText(
                                amount: store.totalBalance,
                                masked: store.hideBalances,
                                size: 40
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.70)

                            // Signature Cashflow Pulse Ratio Bar (Emerald Masuk vs Coral Keluar)
                            VStack(spacing: 5) {
                                GeometryReader { geo in
                                    HStack(spacing: 3) {
                                        Capsule()
                                            .fill(FraxTheme.emeraldBright)
                                            .frame(width: max(12, (geo.size.width - 3) * inflowRatio))
                                        Capsule()
                                            .fill(FraxTheme.coralBright.opacity(0.85))
                                    }
                                }
                                .frame(height: 4.5)

                                HStack {
                                    Text("Masuk \(formatCompactIDR(store.totalIncome, masked: store.hideBalances))")
                                        .font(FraxFont.mono(10.5))
                                        .foregroundStyle(FraxTheme.emeraldBright.opacity(0.92))
                                    Spacer()
                                    Text("Keluar \(formatCompactIDR(store.totalExpense, masked: store.hideBalances))")
                                        .font(FraxFont.mono(10.5))
                                        .foregroundStyle(Color.white.opacity(0.54))
                                }
                            }
                            .padding(.top, 2)
                        }
                        .padding(.horizontal, 18)

                        // 4. Frax 3-Pill Tactile Action Bar (+ Catat, Transfer, Tempel Notif!)
                        HStack(spacing: 9) {
                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                onOpenQuickEntry()
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus")
                                        .font(.system(size: 13, weight: .bold))
                                    Text("Catat")
                                        .font(FraxFont.bold(13.5))
                                }
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(FraxTheme.goldLight, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                onOpenQuickEntry()
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "arrow.left.arrow.right")
                                        .font(.system(size: 12, weight: .semibold))
                                    Text("Transfer")
                                        .font(FraxFont.semiBold(13.5))
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(Color.white.opacity(0.11), lineWidth: 0.75))
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                quickIngestClipboard()
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "doc.on.clipboard")
                                        .font(.system(size: 12, weight: .semibold))
                                    Text("Tempel")
                                        .font(FraxFont.semiBold(13.5))
                                }
                                .foregroundStyle(FraxTheme.goldLight)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(FraxTheme.goldLight.opacity(0.28), lineWidth: 0.75))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 18)

                        // 5. Signature Frax 2-Column Editorial Bento Cards (Distinctive Frax Architecture!)
                        HStack(spacing: 10) {
                            Button(action: onOpenLaporan) {
                                bentoDarkTile(
                                    label: "ARUS BERSIH",
                                    value: formatCompactIDR(store.totalIncome - store.totalExpense, masked: store.hideBalances),
                                    badge: "Hemat \(store.savingsRatePercent)%",
                                    accent: FraxTheme.emeraldBright
                                )
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Button(action: onOpenAssets) {
                                bentoDarkTile(
                                    label: "KEKAYAAN BERSIH",
                                    value: formatCompactIDR(store.netWorth, masked: store.hideBalances),
                                    badge: String(format: "ROI %@%.1f%%", store.totalAssetsROI >= 0 ? "+" : "", store.totalAssetsROI),
                                    accent: FraxTheme.goldLight
                                )
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 16)
                    }

                    // MARK: - BOTTOM 60% PURE WHITE ROUNDED SHEET ("Aktivitas Terbaru")
                    VStack(alignment: .leading, spacing: 14) {
                        Capsule()
                            .fill(Color.black.opacity(0.12))
                            .frame(width: 36, height: 4)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)

                        HStack(spacing: 8) {
                            Text("Aktivitas")
                                .font(FraxFont.displaySemi(17))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)

                            Spacer(minLength: 4)

                            // Compact inline pill filter (Semua · Keluar · Masuk — strict single-line!)
                            HStack(spacing: 2) {
                                filterChip("Semua", idx: 0)
                                filterChip("Keluar", idx: 1)
                                filterChip("Masuk", idx: 2)
                            }
                            .padding(3)
                            .background(FraxTheme.canvas, in: Capsule())

                            Button(action: onOpenSearch) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .frame(width: 32, height: 32)
                                    .background(FraxTheme.canvas, in: Circle())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 18)

                        if filteredRecentTx.isEmpty {
                            VStack(spacing: 8) {
                                Text("Belum ada aktivitas")
                                    .font(FraxFont.semiBold(14.5))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Text("Ketuk tombol + emas untuk mencatat transaksi atau salin notifikasi bankmu.")
                                    .font(FraxFont.regular(12.5))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 36)
                            .padding(.horizontal, 28)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(Array(filteredRecentTx.prefix(12).enumerated()), id: \.element.id) { idx, tx in
                                    Button {
                                        selectedTx = tx
                                    } label: {
                                        transactionRow(tx)
                                    }
                                    .buttonStyle(.plain)

                                    if idx < min(12, filteredRecentTx.count) - 1 {
                                        Divider().background(FraxTheme.hairline).padding(.leading, 68)
                                    }
                                }
                            }
                            .padding(.horizontal, 6)
                        }
                    }
                    .padding(.bottom, 118)
                    .frame(maxWidth: .infinity, minHeight: 380, alignment: .top)
                    .background(
                        Color.white
                            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous))
                    )
                }
            }
        }
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-UITestStreak") {
                showStreakSheet = true
            }
        }
        .sheet(isPresented: $showStreakSheet) {
            FraxStreakSheet()
        }
        .sheet(item: $selectedTx) { tx in
            TransactionDetailSheet(transaction: tx)
                .preferredColorScheme(.light)
        }
    }

    private func bentoDarkTile(label: String, value: String, badge: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(FraxFont.mono(9.5))
                    .tracking(0.8)
                    .foregroundStyle(Color.white.opacity(0.48))
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.35))
            }

            Text(value)
                .font(FraxFont.display(21))
                .monospacedDigit()
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(badge)
                .font(FraxFont.monoBold(10.5))
                .foregroundStyle(accent)
                .lineLimit(1)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: "151821"), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 0.75))
    }

    private func filterChip(_ title: String, idx: Int) -> some View {
        let active = txFilterKind == idx
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.snappy(duration: 0.2)) { txFilterKind = idx }
        } label: {
            Text(title)
                .font(active ? FraxFont.semiBold(11) : FraxFont.medium(11))
                .foregroundStyle(active ? .white : FraxTheme.inkSecondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(active ? FraxTheme.darkCard : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func transactionRow(_ tx: FinanceTransaction) -> some View {
        let isIncome = tx.type == .income
        let accName = store.accounts.first(where: { $0.id == tx.accountId })?.institution ?? "Dompet"
        return HStack(spacing: 12) {
            Image(systemName: symbolForCategory(tx.category))
                .font(.system(size: 14.5, weight: .semibold))
                .foregroundStyle(isIncome ? FraxTheme.emerald : FraxTheme.inkPrimary)
                .frame(width: 40, height: 40)
                .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 13, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(tx.merchant)
                    .font(FraxFont.semiBold(14))
                    .foregroundStyle(FraxTheme.inkPrimary)
                    .lineLimit(1)
                Text("\(tx.category) · \(accName)")
                    .font(FraxFont.regular(11.5))
                    .foregroundStyle(FraxTheme.inkSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text("\(isIncome ? "+" : "-")\(formatIDR(tx.amount, masked: store.hideBalances))")
                .font(FraxFont.displaySemi(14))
                .monospacedDigit()
                .foregroundStyle(isIncome ? FraxTheme.emerald : FraxTheme.inkPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }

    private func quickIngestClipboard() {
        let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !clip.isEmpty, let parsed = EmailMutasiParser.parse(clip) {
            _ = store.ingestParsedMutasi(parsed, rawText: clip, source: .autoDetect)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            onOpenQuickEntry()
        }
    }
}
