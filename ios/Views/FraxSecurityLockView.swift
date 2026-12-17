import SwiftUI

/// Native iOS Lock-Screen Tactile Keypad Style (instant press bloom, zero lag, zero bordered AI slop!)
private struct FraxKeypadPressStyle: ButtonStyle {
    var darkSurface: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                Circle()
                    .fill(
                        darkSurface
                            ? Color.white.opacity(configuration.isPressed ? 0.22 : 0.065)
                            : FraxTheme.obsidian.opacity(configuration.isPressed ? 0.12 : 0.045)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.easeOut(duration: 0.10), value: configuration.isPressed)
    }
}

private let FRAX_KEYPAD_LETTERS: [String: String] = [
    "2": "ABC", "3": "DEF", "4": "GHI",
    "5": "JKL", "6": "MNO", "7": "PQRS",
    "8": "TUV", "9": "WXYZ"
]

// MARK: - 1. Swiss Private-Banking Minimalist PIN & Face ID Lock Screen (Zero AI Slop!)
struct FraxSecurityLockView: View {
    @EnvironmentObject var store: FraxStore
    @State private var enteredPin: String = ""
    @State private var errorMsg: String?
    @State private var shakeOffset: CGFloat = 0
    @State private var isPromptingBio: Bool = false

    private var requiresPin: Bool {
        ProcessInfo.processInfo.arguments.contains("-UITestLockScreen") || (store.pinEnabled && FraxPinVault.hasPin)
    }

    private var showBioKey: Bool {
        ProcessInfo.processInfo.arguments.contains("-UITestLockScreen") || store.faceIDEnabled
    }

    var body: some View {
        ZStack {
            // Pure calm matte obsidian canvas — zero cheesy radial glow!
            Color(hex: "0C0E12").ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 48)

                // Clean Minimal Brand Mark & Account Context
                VStack(spacing: 14) {
                    Image("frax_brand_icon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(spacing: 5) {
                        Text(requiresPin ? "Masukkan PIN" : "Verifikasi \(BiometricAuth.biometryLabel)")
                            .font(FraxFont.semiBold(21))
                            .tracking(-0.4)
                            .foregroundStyle(FraxTheme.darkInkPrimary)

                        Text(store.currentUser?.email ?? "Frax")
                            .font(FraxFont.regular(13))
                            .foregroundStyle(Color.white.opacity(0.46))
                    }
                }

                Spacer(minLength: 28)

                if requiresPin {
                    // Precision 6-Dot Indicator (Crisp Hairline Rings -> Instant Gold Fill)
                    HStack(spacing: 18) {
                        ForEach(0..<6, id: \.self) { idx in
                            let filled = idx < enteredPin.count
                            Circle()
                                .fill(filled ? FraxTheme.goldLight : Color.clear)
                                .frame(width: 11, height: 11)
                                .overlay(
                                    Circle().stroke(
                                        filled ? FraxTheme.goldLight : Color.white.opacity(0.32),
                                        lineWidth: 1.25
                                    )
                                )
                                .scaleEffect(filled ? 1.16 : 1.0)
                                .animation(.spring(response: 0.20, dampingFraction: 0.62), value: enteredPin.count)
                        }
                    }
                    .offset(x: shakeOffset)
                    .padding(.bottom, 14)
                }

                // Reserved Single-Line Error Slot (prevents layout jump!)
                Text(errorMsg ?? " ")
                    .font(FraxFont.medium(12.5))
                    .foregroundStyle(FraxTheme.coralBright)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .frame(minHeight: 20)

                Spacer(minLength: 24)

                if requiresPin {
                    pinKeypad
                        .padding(.horizontal, 34)
                } else {
                    Button {
                        triggerBiometrics()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: BiometricAuth.biometryIcon)
                                .font(.system(size: 19, weight: .medium))
                            Text("Buka dengan \(BiometricAuth.biometryLabel)")
                                .font(FraxFont.semiBold(15.5))
                        }
                        .foregroundStyle(FraxTheme.obsidian)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 15)
                        .background(FraxTheme.goldLight, in: Capsule())
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }

                Spacer(minLength: 42)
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
        return VStack(spacing: 16) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 24) {
                    ForEach(row, id: \.self) { key in
                        if key.isEmpty {
                            Color.clear.frame(width: 76, height: 76)
                        } else if key == "BIO" {
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                triggerBiometrics()
                            } label: {
                                Image(systemName: BiometricAuth.biometryIcon)
                                    .font(.system(size: 24, weight: .regular))
                                    .foregroundStyle(FraxTheme.goldLight)
                                    .frame(width: 76, height: 76)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(BiometricAuth.biometryLabel)
                        } else if key == "DEL" {
                            Button {
                                if !enteredPin.isEmpty {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    enteredPin.removeLast()
                                    errorMsg = nil
                                }
                            } label: {
                                Image(systemName: "delete.left")
                                    .font(.system(size: 21, weight: .regular))
                                    .foregroundStyle(Color.white.opacity(enteredPin.isEmpty ? 0.20 : 0.85))
                                    .frame(width: 76, height: 76)
                            }
                            .buttonStyle(.plain)
                            .disabled(enteredPin.isEmpty)
                            .accessibilityLabel("Hapus")
                        } else {
                            Button {
                                handleDigit(key)
                            } label: {
                                VStack(spacing: 1) {
                                    Text(key)
                                        .font(FraxFont.medium(29))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.darkInkPrimary)
                                    Text(FRAX_KEYPAD_LETTERS[key] ?? " ")
                                        .font(FraxFont.medium(8.5))
                                        .tracking(1.4)
                                        .foregroundStyle(Color.white.opacity(0.32))
                                }
                                .frame(width: 76, height: 76)
                            }
                            .buttonStyle(FraxKeypadPressStyle(darkSurface: true))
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
                withAnimation(.easeOut(duration: 0.20)) {
                    store.isBiometricUnlocked = true
                }
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                errorMsg = "PIN tidak cocok"
                withAnimation(.spring(response: 0.07, dampingFraction: 0.25)) { shakeOffset = 12 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.07) {
                    withAnimation(.spring(response: 0.07, dampingFraction: 0.25)) { shakeOffset = -12 }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                    withAnimation(.spring(response: 0.10, dampingFraction: 0.65)) { shakeOffset = 0 }
                    enteredPin = ""
                }
            }
        }
    }

    private func triggerBiometrics() {
        guard !isPromptingBio else { return }
        isPromptingBio = true
        Task {
            let res = await BiometricAuth.authenticate(reason: "Buka Frax dengan \(BiometricAuth.biometryLabel)")
            await MainActor.run {
                isPromptingBio = false
                if res.success {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    withAnimation(.easeOut(duration: 0.20)) {
                        store.isBiometricUnlocked = true
                    }
                } else if !res.cancelled, let msg = res.message {
                    errorMsg = msg
                }
            }
        }
    }
}

// MARK: - 2. Minimalist Pro 6-Digit PIN Setup Sheet (Matched Borderless Native Tactile Keypad)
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

                VStack(spacing: 0) {
                    Spacer(minLength: 32)

                    VStack(spacing: 6) {
                        Text(step == 0 ? "Buat PIN 6 Digit" : "Konfirmasi PIN")
                            .font(FraxFont.semiBold(22))
                            .tracking(-0.4)
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Text(step == 0
                             ? "Gunakan 6 angka untuk mengunci Frax"
                             : "Masukkan ulang PIN yang baru kamu buat")
                            .font(FraxFont.regular(13.5))
                            .foregroundStyle(FraxTheme.inkSecondary)
                    }

                    Spacer(minLength: 26)

                    HStack(spacing: 18) {
                        ForEach(0..<6, id: \.self) { idx in
                            let filled = idx < currentInput.count
                            Circle()
                                .fill(filled ? FraxTheme.obsidian : Color.clear)
                                .frame(width: 11, height: 11)
                                .overlay(
                                    Circle().stroke(
                                        filled ? FraxTheme.obsidian : FraxTheme.hairlineStrong,
                                        lineWidth: 1.25
                                    )
                                )
                                .scaleEffect(filled ? 1.15 : 1.0)
                                .animation(.spring(response: 0.20, dampingFraction: 0.65), value: currentInput.count)
                        }
                    }
                    .padding(.bottom, 12)

                    Text(errorMsg ?? " ")
                        .font(FraxFont.medium(12.5))
                        .foregroundStyle(FraxTheme.coral)
                        .frame(minHeight: 20)

                    Spacer(minLength: 20)

                    let rows: [[String]] = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["", "0", "DEL"]]
                    VStack(spacing: 14) {
                        ForEach(rows, id: \.self) { row in
                            HStack(spacing: 22) {
                                ForEach(row, id: \.self) { key in
                                    if key.isEmpty {
                                        Color.clear.frame(width: 74, height: 74)
                                    } else if key == "DEL" {
                                        Button {
                                            if !currentInput.isEmpty {
                                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                                currentInput.removeLast()
                                            }
                                        } label: {
                                            Image(systemName: "delete.left")
                                                .font(.system(size: 20, weight: .regular))
                                                .foregroundStyle(FraxTheme.inkPrimary.opacity(currentInput.isEmpty ? 0.25 : 0.85))
                                                .frame(width: 74, height: 74)
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(currentInput.isEmpty)
                                    } else {
                                        Button {
                                            appendDigit(key)
                                        } label: {
                                            VStack(spacing: 1) {
                                                Text(key)
                                                    .font(FraxFont.medium(28))
                                                    .monospacedDigit()
                                                    .foregroundStyle(FraxTheme.inkPrimary)
                                                Text(FRAX_KEYPAD_LETTERS[key] ?? " ")
                                                    .font(FraxFont.medium(8.5))
                                                    .tracking(1.4)
                                                    .foregroundStyle(FraxTheme.inkSecondary.opacity(0.6))
                                            }
                                            .frame(width: 74, height: 74)
                                        }
                                        .buttonStyle(FraxKeypadPressStyle(darkSurface: false))
                                    }
                                }
                            }
                        }
                    }

                    Spacer(minLength: 36)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                        .font(FraxFont.medium(15))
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
                withAnimation(.snappy(duration: 0.26)) { step = 1 }
            } else {
                if currentInput == firstPin {
                    FraxPinVault.savePin(currentInput)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    onComplete(currentInput)
                    dismiss()
                } else {
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                    errorMsg = "PIN tidak cocok, ulangi lagi"
                    currentInput = ""
                    step = 0
                    firstPin = ""
                }
            }
        }
    }
}
