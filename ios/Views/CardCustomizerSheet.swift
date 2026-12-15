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
                Section("Material Kartu Frax") {
                    ForEach(CardFinish.allCases, id: \.self) { finish in
                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            store.updateCardStyle(accountId: account.id, finish: finish, startHex: nil, endHex: nil, imageData: nil)
                            dismiss()
                        } label: {
                            HStack {
                                Text(finish.rawValue)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if account.finish == finish && account.customImageData == nil {
                                    Image(systemName: "checkmark").foregroundStyle(FraxTheme.gold)
                                }
                            }
                        }
                    }
                }

                Section("Foto Kartu Fisik Asli") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Upload Foto Kartu dari Galeri", systemImage: "photo.on.rectangle.angled")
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
    }
}
