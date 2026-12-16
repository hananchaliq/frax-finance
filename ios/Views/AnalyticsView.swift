import SwiftUI

struct AnalyticsView: View {
    @EnvironmentObject var store: FraxStore
    @State private var aiQuestion = ""
    @State private var aiAnswer = "Tanyakan apapun tentang Safe-to-Spend, tagihan terdekat, atau arus kas Frax-mu."

    private var categoryBreakdown: [(category: String, amount: Double)] {
        let expenses = store.transactions.filter { $0.type == .expense }
        let grouped = Dictionary(grouping: expenses, by: \.category)
        return grouped.map { ($0.key, $0.value.reduce(0) { $0 + $1.amount }) }.sorted { $0.amount > $1.amount }
    }

    var body: some View {
        ZStack {
            FraxTheme.pearl.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Analitik & Frax AI")
                        .font(FraxFont.extraBold(28))
                        .foregroundStyle(FraxTheme.obsidian)
                        .padding(.horizontal)

                    // Savvr-style Frax AI Assistant Card (30% Obsidian + Gold Accent)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "sparkles").foregroundStyle(FraxTheme.goldLight)
                            Text("Frax AI Assistant").font(FraxFont.bold(16)).foregroundStyle(.white)
                        }
                        Text(aiAnswer).font(FraxFont.regular(13)).foregroundStyle(.white.opacity(0.85))

                        HStack(spacing: 8) {
                            TextField("", text: $aiQuestion, prompt: Text("Tanya: aman jajan berapa?").foregroundStyle(.white.opacity(0.55)))
                                .font(FraxFont.medium(13))
                                .padding(10)
                                .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .foregroundStyle(.white)
                                .tint(FraxTheme.goldLight)
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                aiAnswer = store.askFraxAI(aiQuestion)
                                aiQuestion = ""
                            } label: {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(FraxTheme.goldLight)
                            }
                        }
                    }
                    .padding(18)
                    .background(FraxTheme.obsidian, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(FraxTheme.gold.opacity(0.45), lineWidth: 1))
                    .padding(.horizontal)

                    // 50 / 30 / 20 Budget Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Safe-to-Spend Harian").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.mutedInk)
                                Text(formatIDR(store.dailySafeToSpend, masked: store.hideBalances))
                                    .font(FraxFont.extraBold(22)).monospacedDigit().foregroundStyle(FraxTheme.emerald)
                            }
                            Spacer()
                            Text("50 / 30 / 20")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }
                        GeometryReader { geo in
                            HStack(spacing: 4) {
                                RoundedRectangle(cornerRadius: 4).fill(FraxTheme.obsidian).frame(width: geo.size.width * 0.5)
                                RoundedRectangle(cornerRadius: 4).fill(FraxTheme.gold).frame(width: geo.size.width * 0.3)
                                RoundedRectangle(cornerRadius: 4).fill(FraxTheme.emerald).frame(width: geo.size.width * 0.18)
                            }
                        }.frame(height: 10)
                        HStack {
                            Text("Kebutuhan 50%").foregroundStyle(FraxTheme.obsidian)
                            Spacer()
                            Text("Keinginan 30%").foregroundStyle(FraxTheme.gold)
                            Spacer()
                            Text("Tabungan 20%").foregroundStyle(FraxTheme.emerald)
                        }.font(.caption2.weight(.semibold))
                    }
                    .padding(18)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal)

                    // Category Breakdown
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Pengeluaran per Kategori").font(FraxFont.bold(16)).foregroundStyle(FraxTheme.obsidian)
                        if categoryBreakdown.isEmpty {
                            Text("Belum ada data pengeluaran.").font(FraxFont.regular(12)).foregroundStyle(FraxTheme.mutedInk)
                        } else {
                            let maxVal = max(1, categoryBreakdown.first?.amount ?? 1)
                            ForEach(categoryBreakdown, id: \.category) { item in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(item.category).font(FraxFont.medium(14))
                                        Spacer()
                                        Text(formatIDR(item.amount, masked: store.hideBalances)).font(FraxFont.bold(14)).monospacedDigit()
                                    }
                                    GeometryReader { geo in
                                        RoundedRectangle(cornerRadius: 4).fill(FraxTheme.gold).frame(width: geo.size.width * CGFloat(item.amount / maxVal))
                                    }.frame(height: 6)
                                }
                            }
                        }
                    }
                    .padding(18)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal)
                }
                .padding(.top, 10)
                .padding(.bottom, 100)
            }
        }
    }
}
