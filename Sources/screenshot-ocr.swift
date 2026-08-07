import AppKit
import Foundation
import Vision

guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write(
        Data("usage: screenshot-ocr <image>\n".utf8)
    )
    exit(2)
}

let path = CommandLine.arguments[1]
guard let image = NSImage(contentsOfFile: path),
      let cgImage = image.cgImage(
          forProposedRect: nil,
          context: nil,
          hints: nil
      ) else {
    exit(1)
}

let request = VNRecognizeTextRequest()
request.recognitionLevel = .accurate
request.usesLanguageCorrection = true

do {
    try VNImageRequestHandler(cgImage: cgImage).perform([request])
} catch {
    exit(1)
}

guard let results = request.results, !results.isEmpty else {
    exit(0)
}

func isMeaningful(_ string: String) -> Bool {
    let letters = string.filter(\.isLetter).count
    let digits = string.filter(\.isNumber).count
    return letters >= 3 && letters > digits
}

var bestString = ""
var bestHeight: CGFloat = 0

for observation in results {
    guard let candidate = observation.topCandidates(1).first,
          candidate.confidence > 0.3,
          isMeaningful(candidate.string),
          observation.boundingBox.height > bestHeight else {
        continue
    }

    bestHeight = observation.boundingBox.height
    bestString = candidate.string
}

if bestString.isEmpty {
    let lines = results.compactMap { $0.topCandidates(1).first?.string }
    bestString = lines.first(where: isMeaningful) ?? lines.first ?? ""
}

print(bestString)
