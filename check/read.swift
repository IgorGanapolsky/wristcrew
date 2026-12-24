import AppKit
import Vision
// Prints the words in each picture, because the log is easier to read than an artifact.
for f in CommandLine.arguments.dropFirst() {
    guard let i = NSImage(contentsOfFile: f)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else { continue }
    let r = VNRecognizeTextRequest(); r.recognitionLevel = .accurate
    try? VNImageRequestHandler(cgImage: i).perform([r])
    print("SEEN \((f as NSString).lastPathComponent): " + (r.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: " / "))
}
