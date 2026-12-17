import Foundation
import UIKit
import Vision

enum ReceiptOCRService {
    /// Thread-safe, single-resume Vision OCR extractor for iOS receipts & transfer screenshots
    static func extractText(from imageData: Data) async -> String? {
        guard let image = UIImage(data: imageData), let cgImage = image.cgImage else { return nil }
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = .accurate
                request.recognitionLanguages = ["id-ID", "en-US"]
                request.usesLanguageCorrection = true
                let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
                do {
                    try handler.perform([request])
                    let obs = request.results ?? []
                    let lines = obs.compactMap { $0.topCandidates(1).first?.string }
                    let joined = lines.joined(separator: "\n")
                    continuation.resume(returning: joined.isEmpty ? nil : joined)
                } catch {
                    continuation.resume(returning: nil)
                }
            }
        }
    }
}
