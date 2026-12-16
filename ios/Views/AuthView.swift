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
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    Spacer().frame(height: 28)

                    // Real Sculpted Minimalist Liquid Glass Brand AppIcon (Auralys-grade)
                    Image("frax_brand_icon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 92, height: 92)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(FraxTheme.gold.opacity(0.35), lineWidth: 1)
                        )
                        .shadow(color: FraxTheme.obsidian.opacity(0.18), radius: 18, y: 10)

                    VStack(spacing: 6) {
                        Text("Frax")
                            .font(FraxFont.extraBold(34))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Text("Private Wealth • Cloud Vault AES-256")
                            .font(FraxFont.medium(14))
                            .foregroundStyle(FraxTheme.inkSecondary)
                    }

                    // 30% Deep Obsidian Auth Vault Card
                    VStack(spacing: 14) {
                        HStack(spacing: 4) {
                            authModePill("Buat Brankas", active: isRegister) { isRegister = true }
                            authModePill("Masuk", active: !isRegister) { isRegister = false }
                        }
                        .padding(4)
                        .background(Color.white.opacity(0.08), in: Capsule())

                        if isRegister {
                            glassField(prompt: "Nama Tampilan", text: $name)
                        }

                        glassField(prompt: "Email Akun", text: $email, isEmail: true)

                        SecureField("", text: $password, prompt: Text("Kata Sandi Brankas").foregroundStyle(Color.white.opacity(0.5)))
                            .font(FraxFont.medium(15))
                            .padding(15)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.14), lineWidth: 0.8))
                            .foregroundStyle(.white)
                            .tint(FraxTheme.goldLight)

                        if let errorMsg {
                            Text(errorMsg)
                                .font(FraxFont.medium(12))
                                .foregroundStyle(Color(hex: "FCA5A5"))
                                .multilineTextAlignment(.center)
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            submit()
                        } label: {
                            Text(isRegister ? "Buat Akun & Kunci Brankas" : "Masuk & Pulihkan Cloud")
                                .font(FraxFont.bold(15))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }
                        .buttonStyle(FraxTactileButtonStyle())

                        HStack(spacing: 6) {
                            Image(systemName: "icloud.and.arrow.down.fill")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(FraxTheme.goldLight)
                            Text("Pindah HP? Cukup login akunmu — semua kartu, saldo & riwayat otomatis kembali.")
                                .font(FraxFont.regular(11))
                                .foregroundStyle(FraxTheme.darkInkSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, 2)
                    }
                    .padding(22)
                    .fraxDarkCard(cornerRadius: 28)
                    .padding(.horizontal, 20)

                    // Cross-Device Restore Pill (iOS <-> Android offline token backup)
                    Button {
                        showRestoreSheet = true
                    } label: {
                        Label("Pulihkan Offline Backup (Token FRAX1)", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                            .font(FraxFont.semiBold(13))
                            .foregroundStyle(FraxTheme.goldDeep)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 13)
                            .fraxGlassCard(cornerRadius: 24)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
                .padding(.bottom, 32)
            }
        }
        .sheet(isPresented: $showRestoreSheet) {
            NavigationStack {
                Form {
                    Section("Token Vault (FRAX1:...)") {
                        TextEditor(text: $restoreToken).frame(minHeight: 110)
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
                        .foregroundStyle(FraxTheme.goldDeep)
                    }
                }
            }
            .preferredColorScheme(.light)
        }
    }

    private func authModePill(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { action() }
        } label: {
            Text(title)
                .font(FraxFont.bold(14))
                .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.68))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(active ? FraxTheme.goldLight : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func glassField(prompt: String, text: Binding<String>, isEmail: Bool = false) -> some View {
        TextField("", text: text, prompt: Text(prompt).foregroundStyle(Color.white.opacity(0.5)))
            .font(FraxFont.medium(15))
            .keyboardType(isEmail ? .emailAddress : .default)
            .textInputAutocapitalization(isEmail ? .never : .words)
            .autocorrectionDisabled(isEmail)
            .padding(15)
            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 0.8))
            .foregroundStyle(.white)
            .tint(FraxTheme.goldLight)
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
