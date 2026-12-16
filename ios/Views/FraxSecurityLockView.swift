import SwiftUI

// MARK: - 1. Full-Screen Working Vault Security Lock Gate (Real 6-Digit PIN + Face ID / Touch ID!)
struct FraxSecurityLockView: View {
    @EnvironmentObject var store: FraxStore
    @State private var enteredPin: String = ""
    @State private var errorMsg: String?
    @State private var shakePhase: CGFloat = 0
    @State private var isPromptingBio: Bool = false

    private var requiresPin: Bool {
        ProcessInfo.processInfo.arguments.contains("-UITestLockScreen") || (store.pinEnabled && FraxPinVault.hasPin)
    }

    private var showBioKey: Bool {
        ProcessInfo.processInfo.arguments.contains("-UITestLockScreen") || store.faceIDEnabled
    }

    var body: some View {
        ZStack {
            FraxTheme.darkCard.ignoresSafeArea()

            // Subtle luxury gold glow behind emblem
            RadialGradient(
                colors: [FraxTheme.goldLight.opacity(0.14), Color.clear],
                center: .top,
                startRadius: 20,
                endRadius: 340
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                // Sculpted Brand Emblem + Status
                VStack(spacing: 12) {
                    Image("frax_brand_icon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 68, height: 68)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(FraxTheme.goldLight.opacity(0.4), lineWidth: 0.9))
                        .shadow(color: Color.black.opacity(0.5), radius: 14, y: 8)

                    Text("Brankas Frax Terkunci")
                        .font(FraxFont.extraBold(22))
                        .foregroundStyle(FraxTheme.darkInkPrimary)

                    Text(requiresPin
                         ? "Masukkan PIN 6 digit atau gunakan \(BiometricAuth.biometryLabel)"
                         : "Verifikasi dengan \(BiometricAuth.biometryLabel) untuk membuka brankas")
                        .font(FraxFont.regular(13))
                        .foregroundStyle(FraxTheme.darkInkSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                if requiresPin {
                    // 6 Animated Gold PIN Dots
                    HStack(spacing: 16) {
                        ForEach(0..<6, id: \.self) { idx in
                            let filled = idx < enteredPin.count
                            Circle()
                                .fill(filled ? FraxTheme.goldLight : Color.white.opacity(0.12))
                                .frame(width: 15, height: 15)
                                .overlay(Circle().stroke(filled ? FraxTheme.goldLight : Color.white.opacity(0.28), lineWidth: 1.2))
                                .scaleEffect(filled ? 1.15 : 1.0)
                                .animation(.spring(response: 0.22, dampingFraction: 0.65), value: enteredPin.count)
                        }
                    }
                    .offset(x: shakePhase)
                    .padding(.vertical, 8)
                }

                if let errorMsg {
                    Text(errorMsg)
                        .font(FraxFont.semiBold(12.5))
                        .foregroundStyle(FraxTheme.coralBright)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                } else {
                    Text(" ").font(FraxFont.semiBold(12.5))
                }

                if requiresPin {
                    // Crisp Tactile 0-9 Numeric Vault Keypad
                    pinKeypad
                        .padding(.horizontal, 36)
                } else {
                    Button {
                        triggerBiometrics()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: BiometricAuth.biometryIcon)
                                .font(.system(size: 20, weight: .bold))
                            Text("Buka dengan \(BiometricAuth.biometryLabel)")
                                .font(FraxFont.bold(16))
                        }
                        .foregroundStyle(FraxTheme.obsidian)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .background(FraxTheme.goldLight, in: Capsule())
                        .shadow(color: FraxTheme.goldLight.opacity(0.28), radius: 14, y: 6)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }

                Spacer()
            }
        }
        .onAppear {
            if store.faceIDEnabled && !ProcessInfo.processInfo.arguments.contains("-UITestLockScreen") {
                triggerBiometrics()
            }
        }
    }

    private var pinKeypad: some View {
        let rows: [[String]] = [
            ["1", "2", "3"],
            ["4", "5", "6"],
            ["7", "8", "9"],
            [showBioKey ? "BIO" : "", "0", "DEL"]
        ]
        return VStack(spacing: 14) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 22) {
                    ForEach(row, id: \.self) { key in
                        if key.isEmpty {
                            Color.clear.frame(width: 72, height: 72)
                        } else if key == "BIO" {
                            Button {
                                triggerBiometrics()
                            } label: {
                                Image(systemName: BiometricAuth.biometryIcon)
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundStyle(FraxTheme.goldLight)
                                    .frame(width: 72, height: 72)
                                    .background(FraxTheme.goldLight.opacity(0.14), in: Circle())
                                    .overlay(Circle().stroke(FraxTheme.goldLight.opacity(0.38), lineWidth: 0.9))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        } else if key == "DEL" {
                            Button {
                                if !enteredPin.isEmpty {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    enteredPin.removeLast()
                                    errorMsg = nil
                                }
                            } label: {
                                Image(systemName: "delete.left.fill")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(FraxTheme.darkInkSecondary)
                                    .frame(width: 72, height: 72)
                                    .background(Color.white.opacity(0.06), in: Circle())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        } else {
                            Button {
                                handleDigit(key)
                            } label: {
                                Text(key)
                                    .font(FraxFont.bold(26))
                                    .monospacedDigit()
                                    .foregroundStyle(FraxTheme.darkInkPrimary)
                                    .frame(width: 72, height: 72)
                                    .background(FraxTheme.darkCardElevated, in: Circle())
                                    .overlay(Circle().stroke(FraxTheme.darkHairlineStrong, lineWidth: 0.85))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                    }
                }
            }
        }
    }

    private func handleDigit(_ digit: String) {
        guard enteredPin.count < 6 else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        enteredPin.append(digit)
        errorMsg = nil

        if enteredPin.count == 6 {
            if FraxPinVault.verifyPin(enteredPin) {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                withAnimation(.easeOut(duration: 0.22)) {
                    store.isBiometricUnlocked = true
                }
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                errorMsg = "PIN salah. Coba masukkan PIN 6 digit yang benar."
                withAnimation(.spring(response: 0.08, dampingFraction: 0.2)) { shakePhase = 14 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                    withAnimation(.spring(response: 0.08, dampingFraction: 0.2)) { shakePhase = -14 }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                    withAnimation(.spring(response: 0.12, dampingFraction: 0.6)) { shakePhase = 0 }
                    enteredPin = ""
                }
            }
        }
    }

    private func triggerBiometrics() {
        guard !isPromptingBio else { return }
        isPromptingBio = true
        Task {
            let res = await BiometricAuth.authenticate(reason: "Buka kunci Brankas Frax")
            await MainActor.run {
                isPromptingBio = false
                if res.success {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    withAnimation(.easeOut(duration: 0.22)) {
                        store.isBiometricUnlocked = true
                    }
                } else if let msg = res.message {
                    errorMsg = msg
                }
            }
        }
    }
}

// MARK: - 2. Real 6-Digit PIN Setup & Confirmation Sheet (Called from Settings & Onboarding!)
struct FraxPinSetupSheet: View {
    @Environment(\.dismiss) private var dismiss
    var onComplete: (String) -> Void

    @State private var step: Int = 0 // 0=Create, 1=Confirm
    @State private var firstPin: String = ""
    @State private var currentInput: String = ""
    @State private var errorMsg: String?

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                VStack(spacing: 22) {
                    Spacer()

                    VStack(spacing: 8) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(FraxTheme.goldDeep)
                        Text(step == 0 ? "Buat PIN 6 Digit" : "Konfirmasi PIN 6 Digit")
                            .font(FraxFont.extraBold(22))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Text(step == 0
                             ? "PIN ini akan mengunci brankas setiap kali aplikasi dibuka kembali."
                             : "Masukkan ulang 6 digit PIN yang baru saja kamu buat.")
                            .font(FraxFont.regular(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }

                    // 6 Dots
                    HStack(spacing: 14) {
                        ForEach(0..<6, id: \.self) { idx in
                            let filled = idx < currentInput.count
                            Circle()
                                .fill(filled ? FraxTheme.darkCard : FraxTheme.surface)
                                .frame(width: 16, height: 16)
                                .overlay(Circle().stroke(filled ? FraxTheme.gold : FraxTheme.hairlineStrong, lineWidth: 1.5))
                                .scaleEffect(filled ? 1.12 : 1.0)
                                .animation(.spring(response: 0.2, dampingFraction: 0.65), value: currentInput.count)
                        }
                    }
                    .padding(.vertical, 6)

                    if let errorMsg {
                        Text(errorMsg)
                            .font(FraxFont.semiBold(12.5))
                            .foregroundStyle(FraxTheme.coral)
                    } else {
                        Text(" ").font(FraxFont.semiBold(12.5))
                    }

                    // 0-9 Keypad (60% Pearl / 30% Obsidian)
                    let rows: [[String]] = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["", "0", "DEL"]]
                    VStack(spacing: 12) {
                        ForEach(rows, id: \.self) { row in
                            HStack(spacing: 20) {
                                ForEach(row, id: \.self) { key in
                                    if key.isEmpty {
                                        Color.clear.frame(width: 72, height: 72)
                                    } else if key == "DEL" {
                                        Button {
                                            if !currentInput.isEmpty { currentInput.removeLast() }
                                        } label: {
                                            Image(systemName: "delete.left.fill")
                                                .font(.system(size: 19, weight: .semibold))
                                                .foregroundStyle(FraxTheme.inkSecondary)
                                                .frame(width: 72, height: 72)
                                                .background(FraxTheme.surfaceElevated, in: Circle())
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    } else {
                                        Button {
                                            appendDigit(key)
                                        } label: {
                                            Text(key)
                                                .font(FraxFont.bold(24))
                                                .monospacedDigit()
                                                .foregroundStyle(FraxTheme.inkPrimary)
                                                .frame(width: 72, height: 72)
                                                .background(FraxTheme.surface, in: Circle())
                                                .overlay(Circle().stroke(FraxTheme.hairlineStrong, lineWidth: 0.9))
                                                .shadow(color: FraxTheme.obsidian.opacity(0.05), radius: 5, y: 2)
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    }
                                }
                            }
                        }
                    }

                    Spacer()
                }
            }
            .navigationTitle("Atur PIN Brankas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                        .foregroundStyle(FraxTheme.goldDeep)
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private func appendDigit(_ d: String) {
        guard currentInput.count < 6 else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        currentInput.append(d)
        errorMsg = nil

        if currentInput.count == 6 {
            if step == 0 {
                firstPin = currentInput
                currentInput = ""
                withAnimation(.snappy) { step = 1 }
            } else {
                if currentInput == firstPin {
                    FraxPinVault.savePin(currentInput)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    onComplete(currentInput)
                    dismiss()
                } else {
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                    errorMsg = "Konfirmasi PIN tidak cocok. Ulangi lagi."
                    currentInput = ""
                    step = 0
                    firstPin = ""
                }
            }
        }
    }
}
