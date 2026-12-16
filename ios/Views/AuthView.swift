import SwiftUI

/// Frax v9.0 Flagship Fintech Login & Register Screen (60% Pearl / 30% Obsidian / 20% 24K Gold):
/// - Animated 3D Floating Luxury Bank Card Fan Hero Illustration (NEVER plain or bare!)
/// - Fintech-standard Masuk / Daftar layout with labeled icon fields & password visibility toggle
/// - Remembers last logged-in account with 1-tap quick-fill reassurance banner ("Data Aman Tersimpan")
struct AuthView: View {
    @EnvironmentObject var store: FraxStore

    @State private var isRegister: Bool = false
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showPassword: Bool = false
    @State private var showRestoreSheet: Bool = false
    @State private var showGuideSheet: Bool = false
    @State private var restoreToken: String = ""
    @State private var restorePassphrase: String = ""
    @State private var errorMsg: String?

    @State private var heroAppeared: Bool = false
    @State private var floatLoop: Bool = false

    private var savedSummary: SavedAccountSummary? {
        AuthSyncService.shared.lastAccountSummary
    }

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    // 1. Top Brand Bar + Panduan Button
                    HStack {
                        HStack(spacing: 8) {
                            Image("frax_brand_icon")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 34, height: 34)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(FraxTheme.gold.opacity(0.35), lineWidth: 0.8))
                            Text("Frax")
                                .font(FraxFont.extraBold(22))
                                .foregroundStyle(FraxTheme.inkPrimary)
                        }
                        Spacer()
                        Button {
                            showGuideSheet = true
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "book.fill").font(.system(size: 11, weight: .bold))
                                Text("Panduan").font(FraxFont.bold(12))
                            }
                            .foregroundStyle(FraxTheme.goldDeep)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(FraxTheme.surface, in: Capsule())
                            .overlay(Capsule().stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                    // 2. WOW Animated 3D Floating Luxury Bank Cards Hero Stage!
                    ZStack {
                        // Subtle luxury gold glow behind cards on Warm Pearl
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [FraxTheme.goldLight.opacity(0.32), Color.clear],
                                    center: .center,
                                    startRadius: 10,
                                    endRadius: 120
                                )
                            )
                            .frame(width: 240, height: 180)

                        // Left Floating Card: Mandiri Livin' Gold
                        FraxMiniFloatingCardView(
                            assetId: "card_mandiri_gold",
                            bankName: "Mandiri Gold",
                            badge: "VISA",
                            digits: "•••• 9012",
                            balance: "Rp7,2Jt"
                        )
                        .rotationEffect(.degrees(heroAppeared ? -14 : 0))
                        .rotation3DEffect(.degrees(12), axis: (x: 0.2, y: 1, z: 0), perspective: 0.5)
                        .offset(x: heroAppeared ? -68 : 0, y: floatLoop ? 12 : 18)
                        .scaleEffect(0.84)

                        // Right Floating Card: Nusantara Tenun Ende
                        FraxMiniFloatingCardView(
                            assetId: "proc_tenun_ende",
                            bankName: "BSI Tenun",
                            badge: "GPN",
                            digits: "•••• 7734",
                            balance: "Rp4,8Jt"
                        )
                        .rotationEffect(.degrees(heroAppeared ? 14 : 0))
                        .rotation3DEffect(.degrees(-12), axis: (x: 0.2, y: 1, z: 0), perspective: 0.5)
                        .offset(x: heroAppeared ? 68 : 0, y: floatLoop ? 16 : 8)
                        .scaleEffect(0.84)

                        // Center Hero Card: BCA Prioritas Carbon Obsidian
                        FraxMiniFloatingCardView(
                            assetId: "card_bca_prioritas",
                            bankName: "BCA Prioritas",
                            badge: "VISA",
                            digits: "•••• 4821",
                            balance: "Rp18,5Jt"
                        )
                        .rotation3DEffect(.degrees(heroAppeared ? 6 : 18), axis: (x: 1, y: 0, z: 0), perspective: 0.5)
                        .offset(y: floatLoop ? -14 : -8)
                        .scaleEffect(1.0)

                        // Floating Security & Wealth Glass Micro-Badges
                        HStack(spacing: 5) {
                            Image(systemName: "lock.shield.fill").font(.system(size: 10, weight: .bold)).foregroundStyle(FraxTheme.goldDeep)
                            Text("AES-256 Vault").font(FraxFont.bold(10)).foregroundStyle(FraxTheme.inkPrimary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(FraxTheme.surface, in: Capsule())
                        .overlay(Capsule().stroke(FraxTheme.gold.opacity(0.4), lineWidth: 0.8))
                        .shadow(color: FraxTheme.obsidian.opacity(0.10), radius: 8, y: 4)
                        .offset(x: -88, y: -56)

                        HStack(spacing: 5) {
                            Circle().fill(FraxTheme.emerald).frame(width: 6, height: 6)
                            Text("59+ Bank Resmi").font(FraxFont.bold(10)).foregroundStyle(FraxTheme.inkPrimary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(FraxTheme.surface, in: Capsule())
                        .overlay(Capsule().stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                        .shadow(color: FraxTheme.obsidian.opacity(0.10), radius: 8, y: 4)
                        .offset(x: 84, y: 54)
                    }
                    .frame(height: 162)
                    .padding(.top, 4)

                    // 3. Headline
                    VStack(spacing: 4) {
                        Text(isRegister ? "Mulai Brankas Pintarmu" : "Selamat Datang Kembali")
                            .font(FraxFont.extraBold(24))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Text("Pantau seluruh kartu, saldo & mutasi otomatis dalam satu brankas.")
                            .font(FraxFont.regular(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }

                    // Remembered Account Quick-Fill Banner (Zero-Loss Confidence after Logout!)
                    if let saved = savedSummary {
                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            email = saved.email
                            isRegister = false
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 17))
                                    .foregroundStyle(FraxTheme.emerald)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Data Akun Tersimpan Aman: \(saved.email)")
                                        .font(FraxFont.bold(12))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                        .lineLimit(1)
                                    Text("\(saved.accountCount) Kartu • \(saved.txCount) Riwayat Transaksi — Ketuk untuk isi cepat")
                                        .font(FraxFont.regular(11))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.right.circle.fill")
                                    .foregroundStyle(FraxTheme.goldDeep)
                            }
                            .padding(12)
                            .background(FraxTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.emerald.opacity(0.35), lineWidth: 1))
                            .padding(.horizontal, 20)
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }

                    // 4. 30% Deep Obsidian Fintech Auth Vault Card
                    VStack(spacing: 14) {
                        HStack(spacing: 4) {
                            authModePill("Masuk", active: !isRegister) { isRegister = false; errorMsg = nil }
                            authModePill("Daftar Baru", active: isRegister) { isRegister = true; errorMsg = nil }
                        }
                        .padding(4)
                        .background(Color.white.opacity(0.08), in: Capsule())

                        if isRegister {
                            fintechField(icon: "person.fill", prompt: "Nama Lengkap / Panggilan", text: $name)
                        }

                        fintechField(icon: "envelope.fill", prompt: "Email Akun (untuk sinkronisasi & mutasi)", text: $email, isEmail: true)

                        // Password Field with Show/Hide Eye Toggle
                        HStack(spacing: 10) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(FraxTheme.goldLight)
                                .frame(width: 20)

                            if showPassword {
                                TextField("", text: $password, prompt: Text("Kata Sandi Brankas").foregroundStyle(Color.white.opacity(0.48)))
                                    .font(FraxFont.medium(14.5))
                                    .foregroundStyle(.white)
                                    .tint(FraxTheme.goldLight)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                            } else {
                                SecureField("", text: $password, prompt: Text("Kata Sandi Brankas").foregroundStyle(Color.white.opacity(0.48)))
                                    .font(FraxFont.medium(14.5))
                                    .foregroundStyle(.white)
                                    .tint(FraxTheme.goldLight)
                            }

                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Color.white.opacity(0.55))
                            }
                        }
                        .padding(14)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.14), lineWidth: 0.8))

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
                            HStack(spacing: 8) {
                                Image(systemName: isRegister ? "lock.shield.fill" : "arrow.right.circle.fill")
                                    .font(.system(size: 15, weight: .bold))
                                Text(isRegister ? "Buat Akun & Kunci Brankas" : "Masuk & Muat Data Brankas")
                                    .font(FraxFont.bold(15))
                            }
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
                            Text("Logout & pindah HP tetap aman — semua kartu, saldo & riwayat tersimpan terenkripsi di akunmu.")
                                .font(FraxFont.regular(11))
                                .foregroundStyle(FraxTheme.darkInkSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, 2)
                    }
                    .padding(20)
                    .fraxDarkCard(cornerRadius: 26)
                    .padding(.horizontal, 20)

                    // Cross-Device Offline Restore Pill
                    Button {
                        showRestoreSheet = true
                    } label: {
                        Label("Pulihkan Offline Backup (Token FRAX1)", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                            .font(FraxFont.semiBold(12.5))
                            .foregroundStyle(FraxTheme.goldDeep)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .fraxGlassCard(cornerRadius: 24)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            if let saved = savedSummary {
                email = saved.email
                isRegister = false
            } else {
                isRegister = true
            }
            withAnimation(.spring(response: 0.65, dampingFraction: 0.78)) {
                heroAppeared = true
            }
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                floatLoop = true
            }
        }
        .sheet(isPresented: $showGuideSheet) {
            FraxGuideSheet()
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
                .font(FraxFont.bold(13.5))
                .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.68))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(active ? FraxTheme.goldLight : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func fintechField(icon: String, prompt: String, text: Binding<String>, isEmail: Bool = false) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(FraxTheme.goldLight)
                .frame(width: 20)
            TextField("", text: text, prompt: Text(prompt).foregroundStyle(Color.white.opacity(0.48)))
                .font(FraxFont.medium(14.5))
                .keyboardType(isEmail ? .emailAddress : .default)
                .textInputAutocapitalization(isEmail ? .never : .words)
                .autocorrectionDisabled(isEmail)
                .foregroundStyle(.white)
                .tint(FraxTheme.goldLight)
        }
        .padding(14)
        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.14), lineWidth: 0.8))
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
                errorMsg = "Email atau kata sandi tidak cocok. Pastikan sandi sesuai saat mendaftar, atau pilih Daftar Baru."
            }
        }
    }
}
