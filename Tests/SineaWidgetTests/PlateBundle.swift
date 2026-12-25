import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

@testable import Sinea

enum PlateBundle {
    static func make(_ plate: Plate, contents: Data? = nil) throws -> Bundle? {
        let root = FileManager.default.temporaryDirectory.appending(path: "sinea-plates-\(UUID().uuidString)", directoryHint: .isDirectory)
        let folder = root.appending(path: "Plates", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try (contents ?? photo()).write(to: folder.appending(path: "\(plate.rawValue).jpg"))
        return Bundle(url: root)
    }

    static func empty() throws -> Bundle? {
        let root = FileManager.default.temporaryDirectory.appending(path: "sinea-plates-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return Bundle(url: root)
    }

    static func local() throws -> Bundle? {
        let plates = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Resources/Plates").standardized
        guard FileManager.default.fileExists(atPath: plates.path) else { return nil }
        let root = FileManager.default.temporaryDirectory.appending(path: "sinea-plates-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: plates, to: root.appending(path: "Plates", directoryHint: .isDirectory))
        return Bundle(url: root)
    }

    static func photo(width: Int = 1_200, height: Int = 240) -> Data {
        let data = NSMutableData()
        guard
            let context = CGContext(
                data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
            let gradient = CGGradient(
                colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                colors: [
                    CGColor(red: 0.06, green: 0.05, blue: 0.2, alpha: 1), CGColor(red: 0.85, green: 0.5, blue: 0.3, alpha: 1),
                ] as CFArray, locations: [0, 1])
        else { return Data() }
        context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: width, y: height), options: [])
        context.setFillColor(CGColor(red: 1, green: 0.85, blue: 0.6, alpha: 0.9))
        context.fillEllipse(in: CGRect(x: width * 3 / 4, y: height / 3, width: height / 2, height: height / 2))
        guard let image = context.makeImage(),
            let destination = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil)
        else { return Data() }
        CGImageDestinationAddImage(destination, image, nil)
        CGImageDestinationFinalize(destination)
        return data as Data
    }
}
