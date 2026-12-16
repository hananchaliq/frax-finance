import PhotosUI
import SwiftUI

struct CardCustomizerSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    let account: WalletAccount
    @State private var selectedPhoto: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            List {
                Section("7 Material & Tekstur Kartu Frax") {
                    ForEach(CardFinish.allCases, id: \.self) { finish in
                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            store.updateCardStyle(accountId: account.id, finish: finish, startHex: nil, endHex: nil, imageData: nil)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Image(finish.overrideAssetName ?? account.assetName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 52, height: 34)
                                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                Text(finish.rawValue)
                                    .font(FraxFont.semiBold(14))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Spacer()
                                if account.finish == finish && account.customImageData == nil {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(FraxTheme.gold)
                                }
                            }
                        }
                    }
                }

                Section("Foto Kartu Fisik Asli") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Upload Foto Kartu dari Galeri", systemImage: "photo.on.rectangle.angled")
                            .font(FraxFont.semiBold(14))
                    }
                }
            }
            .navigationTitle("Styling \(account.institution)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Tutup") { dismiss() } }
            }
            .onChange(of: selectedPhoto) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        store.updateCardStyle(accountId: account.id, finish: nil, startHex: nil, endHex: nil, imageData: data)
                        dismiss()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
