//
//  ReceiptScanner.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 12/3/26.
//

import UIKit
import Vision

// What the app could read from a receipt photo
struct ReceiptScan {
    var total: Double?
    var merchant: String?
}

// Reads the text of a receipt with Apple's Vision framework (OCR).
// It runs on the phone, so it works without internet and doesn't need an API key.
enum ReceiptScanner {

    // One piece of text Vision found and where it is in the photo
    struct TextBox {
        let text: String
        let box: CGRect   // normalized, (0,0) is the bottom left corner
        var slope: CGFloat = 0   // how tilted the text is, photos are never perfectly straight
    }

    static func recognizeText(in cgImage: CGImage, orientation: CGImagePropertyOrientation) async -> [TextBox] {
        await withCheckedContinuation { continuation in
            let request = VNRecognizeTextRequest { request, _ in
                let observations = request.results as? [VNRecognizedTextObservation] ?? []
                let boxes = observations.compactMap { observation -> TextBox? in
                    guard let text = observation.topCandidates(1).first?.string else { return nil }
                    let width = observation.topRight.x - observation.topLeft.x
                    let slope = width > 0 ? (observation.topRight.y - observation.topLeft.y) / width : 0
                    return TextBox(text: text, box: observation.boundingBox, slope: slope)
                }
                continuation.resume(returning: boxes)
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            // Vision is slow, so it runs in the background
            DispatchQueue.global(qos: .userInitiated).async {
                let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation)
                do {
                    try handler.perform([request])
                } catch {
                    print("Error reading the receipt: \(error)")
                    continuation.resume(returning: [])
                }
            }
        }
    }

    // Vision returns the left and right side of a line as different boxes ("TOTAL" and "$23.48"),
    // so the boxes at the same height are joined into one line, from the top of the receipt down
    static func lines(from boxes: [TextBox]) -> [String] {
        guard !boxes.isEmpty else { return [] }

        // If the photo is a little tilted the right side of a line is higher or lower than the left side,
        // so the height of each box is corrected with the tilt of the receipt.
        // Short words come back almost flat, so the tilt is the median of the widest half of the boxes
        let widest = boxes.sorted { $0.box.width > $1.box.width }.prefix(max(1, boxes.count / 2))
        let slopes = widest.map(\.slope).sorted()
        let tilt = slopes[slopes.count / 2]
        func height(_ box: TextBox) -> CGFloat {
            box.box.midY - tilt * box.box.midX
        }

        let sorted = boxes.sorted { height($0) > height($1) }
        var rows: [[TextBox]] = []

        for box in sorted {
            if let first = rows.last?.first, abs(height(first) - height(box)) < min(first.box.height, box.box.height) * 0.6 {
                rows[rows.count - 1].append(box)
            } else {
                rows.append([box])
            }
        }

        return rows.map { row in
            row.sorted { $0.box.minX < $1.box.minX }.map(\.text).joined(separator: " ")
        }
    }

    // MARK: - Finding the total and the store

    // Words that mean "this line is the total", the first ones win
    private static let totalWords = ["GRAND TOTAL", "AMOUNT DUE", "BALANCE DUE", "TOTAL DUE", "TOTAL"]
    // Lines with "total" that are not the total
    private static let notTotalWords = ["SUBTOTAL", "SUB TOTAL", "SUB-TOTAL", "TAX", "SAVINGS", "ITEMS", "DISCOUNT", "TIP"]

    static func parse(lines: [String]) -> ReceiptScan {
        ReceiptScan(total: findTotal(in: lines), merchant: findMerchant(in: lines))
    }

    static func findTotal(in lines: [String]) -> Double? {
        for word in totalWords {
            for (index, line) in lines.enumerated() {
                let upper = line.uppercased()
                guard upper.contains(word), !notTotalWords.contains(where: { upper.contains($0) }) else { continue }

                // The amount is usually on the same line, if not it's on the next one
                if let amount = amounts(in: line).last {
                    return amount
                }
                if index + 1 < lines.count, let amount = amounts(in: lines[index + 1]).first {
                    return amount
                }
            }
        }

        // No "total" line, the biggest amount on the receipt is probably the total
        return lines.flatMap { amounts(in: $0) }.max()
    }

    // The name of the store is one of the first lines, the first one that is mostly letters
    static func findMerchant(in lines: [String]) -> String? {
        let skipWords = ["RECEIPT", "WELCOME", "THANK", "STORE #", "TEL", "PHONE", "WWW", ".COM"]

        for line in lines.prefix(5) {
            let text = line.trimmingCharacters(in: .whitespacesAndNewlines)
            let letters = text.filter { $0.isLetter }.count
            let upper = text.uppercased()

            guard letters >= 3,
                  Double(letters) / Double(text.count) > 0.6,
                  amounts(in: text).isEmpty,
                  !skipWords.contains(where: { upper.contains($0) }) else { continue }

            // "BOCA FRESH MARKET" looks better as "Boca Fresh Market"
            return text == upper ? text.capitalized : text
        }
        return nil
    }

    // All the prices in a line, like "$1,234.50", "23.48" or "23,48"
    static func amounts(in line: String) -> [Double] {
        let pattern = #"(?<![\d.,])\$?\s?(\d{1,3}(?:,\d{3})+|\d+)[.,](\d{2})(?![\d%])"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }

        let range = NSRange(line.startIndex..., in: line)
        return regex.matches(in: line, range: range).compactMap { match in
            guard let whole = Range(match.range(at: 1), in: line),
                  let cents = Range(match.range(at: 2), in: line) else { return nil }
            let dollars = line[whole].replacingOccurrences(of: ",", with: "")
            return Double("\(dollars).\(line[cents])")
        }
    }
}

// MARK: - UIImage

extension ReceiptScanner {

    static func scan(_ image: UIImage) async -> ReceiptScan {
        guard let cgImage = image.cgImage else { return ReceiptScan() }
        let boxes = await recognizeText(in: cgImage, orientation: CGImagePropertyOrientation(image.imageOrientation))
        return parse(lines: lines(from: boxes))
    }
}

extension CGImagePropertyOrientation {
    // Photos from the camera are rotated, Vision needs to know which way is up
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .upMirrored: self = .upMirrored
        case .down: self = .down
        case .downMirrored: self = .downMirrored
        case .left: self = .left
        case .leftMirrored: self = .leftMirrored
        case .right: self = .right
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
