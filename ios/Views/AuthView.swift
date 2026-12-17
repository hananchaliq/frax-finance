import SwiftUI

/// Frax v12.0 Minimalist Editorial Welcome & Auth Screen (60% Pearl / 30% Obsidian / 20% Gold):
/// - Zero feature-bragging hype or marketing badges!
/// - Top-to-mid gliding lying-down bank card wall (`FraxLyingCardWallView`)
/// - Middle-lower pure brand lockup (`frax_brand_icon` + `Frax`) + quiet Obsidian auth actions!
struct AuthView: View {
    @EnvironmentObject var store: FraxStore

    @State private var showAuthSheet: Bool = false
    @State private var authSheetRegister: Bool = true
    @State private var showGuideSheet: Bool = false

    private var savedSummary: SavedAccountSummary? {
        AuthSyncService.shared.lastAccountSummary
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Top-to-middle: Gliding horizontal rows of lying-down bank cards
                    FraxLyingCardWallView(width: geo.size.width, height: geo.size.height * 0.45)

                    Spacer(minLength: 10)

                    // Slightly below center: Pure App Icon + "Frax" ONLY (zero marketing clutter!)
                    VStack(spacing: 12) {
                        Image("frax_brand_icon")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 66, height: 66)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.gold.opacity(0.35), lineWidth: 0.85))
                            .shadow(color: FraxTheme.obsidian.opacity(0.14), radius: 12, x: 0, y: 6)

                        HStack(spacing: 0) {
                            Text("frax")
                                .font(FraxFont.bold(30))
                                .tracking(-1.0)
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text(".")
                                .font(FraxFont.bold(30))
                                .foregroundStyle(FraxTheme.gold)
                        }
                    }
                    .frame(width: geo.size.width)

                    Spacer(minLength: 24)

                    // Quiet 30% Obsidian Action Dock
                    VStack(spacing: 11) {
                        if let saved = savedSummary {
                            Button {
                                authSheetRegister = false
                                showAuthSheet = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "person.crop.circle.fill")
                                        .foregroundStyle(FraxTheme.goldLight)
                                    Text(saved.email)
                                        .font(FraxFont.medium(12.5))
                                        .foregroundStyle(FraxTheme.darkInkPrimary)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("Lanjut ›")
                                        .font(FraxFont.semiBold(12))
                                        .foregroundStyle(FraxTheme.goldLight)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(FraxTheme.darkHairlineStrong, lineWidth: 0.75))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            authSheetRegister = true
                            showAuthSheet = true
                        } label: {
                            Text("Buat Akun")
                                .font(FraxFont.semiBold(15.5))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }
                        .buttonStyle(FraxTactileButtonStyle())

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            authSheetRegister = false
                            showAuthSheet = true
                        } label: {
                            Text("Masuk")
                                .font(FraxFont.medium(14.5))
                                .foregroundStyle(FraxTheme.darkInkPrimary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13.5)
                                .background(Color.white.opacity(0.08), in: Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.75))
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }
                    .padding(18)
                    .fraxDarkCard(cornerRadius: 26)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 18)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .sheet(isPresented: $showAuthSheet) {
            FraxAuthFormSheet(initialIsRegister: authSheetRegister)
        }
        .sheet(isPresented: $showGuideSheet) {
            FraxGuideSheet()
        }
    }
}

/// Sleek Obsidian Slide-Up Auth Sheet (Clean Email/Password + Eye Toggle + Offline FRAX1 Restore)
struct FraxAuthFormSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    let initialIsRegister: Bool

    @State private var isRegister: Bool = true
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showPassword: Bool = false
    @State private var showRestoreSheet: Bool = false
    @State private var restoreToken: String = ""
    @State private var restorePassphrase: String = ""
    @State private var errorMsg: String?

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.darkCard.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        Image("frax_brand_icon")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(FraxTheme.goldLight.opacity(0.35), lineWidth: 0.85))
                            .padding(.top, 8)

                        Text(isRegister ? "Buat Akun" : "Masuk")
                            .font(FraxFont.semiBold(22))
                            .foregroundStyle(FraxTheme.darkInkPrimary)

                        HStack(spacing: 4) {
                            modePill("Masuk", active: !isRegister) { isRegister = false; errorMsg = nil }
                            modePill("Daftar", active: isRegister) { isRegister = true; errorMsg = nil }
                        }
                        .padding(4)
                        .background(Color.white.opacity(0.08), in: Capsule())

                        VStack(spacing: 12) {
                            if isRegister {
                                fieldRow(icon: "person.fill", prompt: "Nama", text: $name)
                            }
                            fieldRow(icon: "envelope.fill", prompt: "Email", text: $email, isEmail: true)

                            HStack(spacing: 10) {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(FraxTheme.goldLight)
                                    .frame(width: 20)
                                if showPassword {
                                    TextField("", text: $password, prompt: Text("Kata sandi (min. 4)").foregroundStyle(Color.white.opacity(0.45)))
                                        .font(FraxFont.medium(14.5))
                                        .foregroundStyle(.white)
                                        .tint(FraxTheme.goldLight)
                                        .autocorrectionDisabled()
                                        .textInputAutocapitalization(.never)
                                } else {
                                    SecureField("", text: $password, prompt: Text("Kata sandi (min. 4)").foregroundStyle(Color.white.opacity(0.45)))
                                        .font(FraxFont.medium(14.5))
                                        .foregroundStyle(.white)
                                        .tint(FraxTheme.goldLight)
                                }
                                Button { showPassword.toggle() } label: {
                                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                        .foregroundStyle(Color.white.opacity(0.55))
                                }
                            }
                            .padding(14)
                            .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.darkHairlineStrong, lineWidth: 0.8))
                        }

                        if let errorMsg {
                            Text(errorMsg)
                                .font(FraxFont.medium(12))
                                .foregroundStyle(FraxTheme.coralBright)
                                .multilineTextAlignment(.center)
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            submit()
                        } label: {
                            Text(isRegister ? "Lanjutkan" : "Masuk")
                                .font(FraxFont.semiBold(15.5))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15.5)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }
                        .buttonStyle(FraxTactileButtonStyle())

                        Button {
                            showRestoreSheet = true
                        } label: {
                            Label("Pulihkan Token Backup", systemImage: "arrow.triangle.2.circlepath")
                                .font(FraxFont.medium(12.5))
                                .foregroundStyle(FraxTheme.goldLight)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 30)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Tutup") { dismiss() }
                        .foregroundStyle(FraxTheme.goldLight)
                }
            }
            .onAppear {
                isRegister = initialIsRegister
                if !isRegister, let saved = AuthSyncService.shared.lastAccountSummary {
                    email = saved.email
                }
            }
            .sheet(isPresented: $showRestoreSheet) {
                NavigationStack {
                    Form {
                        Section("Token Vault (FRAX1:...)") { TextEditor(text: $restoreToken).frame(minHeight: 110) }
                        Section("Passphrase") { SecureField("Passphrase", text: $restorePassphrase) }
                    }
                    .navigationTitle("Pulihkan Data")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("Batal") { showRestoreSheet = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Pulihkan") {
                                if store.restoreVaultToken(restoreToken, passphrase: restorePassphrase) {
                                    store.register(email: email.isEmpty ? "restored@frax.app" : email, name: "Frax Member", password: password.isEmpty ? restorePassphrase : password)
                                    showRestoreSheet = false
                                    dismiss()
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
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }

    private func modePill(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) { action() }
        } label: {
            Text(title)
                .font(FraxFont.semiBold(13.5))
                .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.68))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(active ? FraxTheme.goldLight : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func fieldRow(icon: String, prompt: String, text: Binding<String>, isEmail: Bool = false) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(FraxTheme.goldLight)
                .frame(width: 20)
            TextField("", text: text, prompt: Text(prompt).foregroundStyle(Color.white.opacity(0.45)))
                .font(FraxFont.medium(14.5))
                .keyboardType(isEmail ? .emailAddress : .default)
                .textInputAutocapitalization(isEmail ? .never : .words)
                .autocorrectionDisabled(isEmail)
                .foregroundStyle(.white)
                .tint(FraxTheme.goldLight)
        }
        .padding(14)
        .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.darkHairlineStrong, lineWidth: 0.8))
    }

    private func submit() {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanEmail.contains("@"), password.count >= 4 else {
            errorMsg = "Masukkan email valid & sandi minimal 4 karakter."
            return
        }
        if isRegister {
            store.register(email: cleanEmail, name: name, password: password)
            dismiss()
        } else {
            if store.login(email: cleanEmail, password: password) {
                dismiss()
            } else {
                errorMsg = "Email atau sandi tidak cocok."
            }
        }
    }
}
