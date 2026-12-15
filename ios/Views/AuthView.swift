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

                    // 30% Obsidian Auth Card
                    VStack(spacing: 16) {
                        Picker("Mode", selection: $isRegister) {
                            Text("Buat Brankas").tag(true)
                            Text("Masuk").tag(false)
                        }
                        .pickerStyle(.segmented)

                        if isRegister {
                            TextField("Nama Tampilan", text: $name)
                                .padding(14)
                                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .foregroundStyle(.white)
                        }

                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(14)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .foregroundStyle(.white)

                        SecureField("Kata Sandi Brankas", text: $password)
                            .padding(14)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .foregroundStyle(.white)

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
