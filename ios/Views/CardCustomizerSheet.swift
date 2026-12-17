import PhotosUI
import SwiftUI

/// Decoupled 98-Design Card Customizer + Custom Photo Upload (60% Pearl / 30% Dark / 20% Gold)
struct CardCustomizerSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    let account: WalletAccount
    @State private var selectedCat: CardStyleCategory = .all
    @State private var selectedPhoto: PhotosPickerItem?

    private let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                VStack(spacing: 14) {
                    // Custom Photo Upload Card
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        HStack(spacing: 12) {
                            Image(systemName: "photo.on.rectangle.angled")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(FraxTheme.goldLight)
                                .frame(width: 42, height: 42)
                                .background(FraxTheme.darkCard, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Gunakan Foto Kartu Fisik Asli")
                                    .font(FraxFont.bold(14))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Text("Upload foto dari galeri untuk corak personal")
                                    .font(FraxFont.regular(12))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                        .padding(14)
                        .fraxGlassCard(cornerRadius: 18)
                        .padding(.horizontal, 18)
                    }
                    .onChange(of: selectedPhoto) { _, newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                store.updateCardStyle(accountId: account.id, finish: nil, startHex: nil, endHex: nil, imageData: data)
                                dismiss()
                            }
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(CardStyleCategory.allCases) { cat in
                                let active = selectedCat == cat
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    withAnimation(.snappy(duration: 0.22)) { selectedCat = cat }
                                } label: {
                                    Text("\(cat.rawValue) (\(FraxCardDesignCatalog.designs(in: cat).count))")
                                        .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                        .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 8)
                                        .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: Capsule())
                                        .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    ScrollView(showsIndicators: false) {
                        LazyVGrid(columns: cols, spacing: 14) {
                            ForEach(FraxCardDesignCatalog.designs(in: selectedCat)) { design in
                                let active = account.customImageData == nil && account.assetName == design.id
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    store.updateCardStyle(accountId: account.id, finish: .brand, startHex: design.startHex, endHex: design.endHex, imageData: nil, designAssetId: design.id)
                                    dismiss()
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        ZStack(alignment: .bottomLeading) {
                                            FraxCardArtworkView(assetId: design.id, useBitmapCache: true)
                                                .frame(height: 94)
                                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                            Text(design.badgeCode)
                                                .font(FraxFont.extraBold(10))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 7)
                                                .padding(.vertical, 3)
                                                .background(.black.opacity(0.55), in: Capsule())
                                                .padding(8)
                                        }
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(active ? FraxTheme.gold : FraxTheme.hairline, lineWidth: active ? 2.4 : 0.8)
                                        )
                                        Text(design.name)
                                            .font(FraxFont.bold(12))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                            .lineLimit(1)
                                    }
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 28)
                    }
                }
                .padding(.top, 10)
            }
            .navigationTitle("Gaya \(account.institution) (\(FraxCardDesignCatalog.allDesigns.count))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Tutup") { dismiss() }
                        .font(FraxFont.semiBold(15))
                        .foregroundStyle(FraxTheme.goldDeep)
                }
            }
        }
        .preferredColorScheme(.light)
    }
}
