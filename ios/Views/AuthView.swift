import SwiftUI

struct AuthView: View {
    @EnvironmentObject var store: FraxStore

    @State private var isRegister: Bool = true
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showRestoreSheet: Bool = false
    @State private var restoreToken: String = ""
    @State private var restorePassphrase: String = ""
    @State private var errorMsg: String?

    var body: some View {
        ZStack {
            FraxTheme.pearl.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    Spacer().frame(height: 24)

                    // Luxury Brand Emblem
                    ZStack {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(FraxTheme.obsidian)
                            .frame(width: 84, height: 84)
                            .overlay(
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .stroke(FraxTheme.gold, lineWidth: 1.5)
                            )
                            .shadow(color: FraxTheme.obsidian.opacity(0.25), radius: 16, x: 0, y: 10)

                        Text("F")
                            .font(.system(size: 42, weight: .black, design: .serif))
                            .foregroundStyle(
                                LinearGradient(colors: [FraxTheme.goldLight, FraxTheme.gold], startPoint: .top, endPoint: .bottom)
                            )
                    }

                    VStack(spacing: 6) {
                        Text("Frax")
                            .font(.system(size: 34, weight: .bold, design: .serif))
                            .foregroundStyle(FraxTheme.obsidian)
                        Text("Private Wealth & Real-Time Vault")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // 30% Obsidian Auth Card (Guaranteed High Contrast!)
                    VStack(spacing: 16) {
                        // Custom High-Contrast Segmented Pill (replaces unreadable system Picker on dark card)
                        HStack(spacing: 4) {
                            Button {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { isRegister = true }
                            } label: {
                                Text("Buat Brankas")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(isRegister ? FraxTheme.obsidian : Color.white.opacity(0.72))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(isRegister ? FraxTheme.goldLight : Color.clear, in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { isRegister = false }
                            } label: {
                                Text("Masuk")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(!isRegister ? FraxTheme.obsidian : Color.white.opacity(0.72))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(!isRegister ? FraxTheme.goldLight : Color.clear, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(4)
                        .background(Color.white.opacity(0.1), in: Capsule())

                        if isRegister {
                            TextField("", text: $name, prompt: Text("Nama Tampilan").foregroundStyle(Color.white.opacity(0.55)))
                                .padding(14)
                                .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .foregroundStyle(.white)
                                .tint(FraxTheme.goldLight)
                        }

                        TextField("", text: $email, prompt: Text("Email").foregroundStyle(Color.white.opacity(0.55)))
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(14)
                            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .foregroundStyle(.white)
                            .tint(FraxTheme.goldLight)

                        SecureField("", text: $password, prompt: Text("Kata Sandi Brankas").foregroundStyle(Color.white.opacity(0.55)))
                            .padding(14)
                            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .foregroundStyle(.white)
                            .tint(FraxTheme.goldLight)

                        if let errorMsg {
                            Text(errorMsg)
                                .font(.caption)
                                .foregroundStyle(Color(hex: "FCA5A5"))
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            submit()
                        } label: {
                            Text(isRegister ? "Buat Akun & Kunci Brankas" : "Masuk ke Frax")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(
                                    LinearGradient(colors: [FraxTheme.goldLight, FraxTheme.gold], startPoint: .leading, endPoint: .trailing),
                                    in: Capsule()
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(22)
                    .background(FraxTheme.obsidian, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(FraxTheme.gold.opacity(0.35), lineWidth: 1)
                    )
                    .padding(.horizontal, 20)

                    // Cross-Device Restore (iOS <-> Android)
                    Button {
                        showRestoreSheet = true
                    } label: {
                        Label("Pindah HP? Pulihkan Vault Terenkripsi (FRAX1)", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(FraxTheme.obsidian)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(Color.white, in: Capsule())
                            .overlay(Capsule().stroke(FraxTheme.gold.opacity(0.5), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 32)
            }
        }
        .sheet(isPresented: $showRestoreSheet) {
            NavigationStack {
                Form {
                    Section("Token Vault (FRAX1:...)") {
                        TextEditor(text: $restoreToken)
                            .frame(minHeight: 110)
                    }
                    Section("Passphrase Enkripsi") {
                        SecureField("Passphrase", text: $restorePassphrase)
                    }
                }
                .navigationTitle("Pulihkan Data HP Lain")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Batal") { showRestoreSheet = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Pulihkan") {
                            if store.restoreVaultToken(restoreToken, passphrase: restorePassphrase) {
                                store.register(email: email.isEmpty ? "restored@frax.app" : email, name: "Frax Member", password: password.isEmpty ? restorePassphrase : password)
                                showRestoreSheet = false
                            } else {
                                errorMsg = "Token atau passphrase tidak cocok."
                            }
                        }
                    }
                }
            }
        }
    }

    private func submit() {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanEmail.contains("@"), password.count >= 4 else {
            errorMsg = "Masukkan email valid & sandi minimal 4 karakter."
            return
        }
        if isRegister {
            store.register(email: cleanEmail, name: name, password: password)
        } else {
            if !store.login(email: cleanEmail, password: password) {
                errorMsg = "Email/sandi belum terdaftar di perangkat ini. Buat Brankas atau Pulihkan Vault."
            }
        }
    }
}
