import AVFoundation
import Foundation
import Speech

@MainActor
final class SpeechInputService: ObservableObject {
    @Published var transcript: String = ""
    @Published var isRecording: Bool = false
    @Published var errorMessage: String?

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "id-ID"))
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    func toggleRecording() {
        if isRecording { stopRecording() } else { Task { await startRecording() } }
    }

    func startRecording() async {
        let auth = await withCheckedContinuation { cont in
            SFSpeechRecognizer.requestAuthorization { cont.resume(returning: $0 == .authorized) }
        }
        guard auth else { errorMessage = "Aktifkan izin Speech Recognition di Pengaturan."; return }
        stopRecording()
        transcript = ""
        errorMessage = nil

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            errorMessage = "Gagal mengakses mikrofon."; return
        }

        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        recognitionRequest = req

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in req.append(buffer) }

        audioEngine.prepare()
        do { try audioEngine.start(); isRecording = true }
        catch { errorMessage = "Audio engine gagal dimulai."; return }

        recognitionTask = recognizer?.recognitionTask(with: req) { [weak self] res, err in
            Task { @MainActor in
                if let res { self?.transcript = res.bestTranscription.formattedString }
                if err != nil || (res?.isFinal ?? false) { self?.stopRecording() }
            }
        }
    }

    func stopRecording() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask = nil
        isRecording = false
    }

    static func parseSpokenTransaction(_ text: String) -> (merchant: String, amount: Double, type: TransactionType)? {
        let lower = text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !lower.isEmpty else { return nil }
        let incomeWords = ["gaji", "masuk", "transfer masuk", "bonus", "dapat", "terima"]
        let type: TransactionType = incomeWords.contains(where: { lower.contains($0) }) ? .income : .expense

        var mult: Double = 1
        if lower.contains("juta") || lower.contains("jt") { mult = 1_000_000 }
        else if lower.contains("ribu") || lower.contains("rb") { mult = 1_000 }

        let digits = lower.components(separatedBy: CharacterSet(charactersIn: "0123456789.,").inverted)
            .first(where: { !$0.isEmpty })?
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: ",", with: ".")

        guard let numStr = digits, let base = Double(numStr), base > 0 else { return nil }
        let amount = base < 1000 && mult > 1 ? base * mult : base
        let cleaned = text.replacingOccurrences(of: #"\b[0-9\.,]+\s*(?:ribu|rb|juta|jt|rupiah|rp)?\b"#, with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return (cleaned.isEmpty ? "Asisten Suara" : cleaned.capitalized, amount, type)
    }
}
