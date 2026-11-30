//
//  Extensions.swift
//  Copyright © 2023 Helpshift. All rights reserved.
//

import Foundation
import SwiftUI
import UIKit

extension String {
    var trimmed: Self {
        self.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isBlank: Bool {
        self.trimmed.isEmpty
    }

    var toDictionary: [String: Any]? {
        guard let data = self.data(using: .utf8) else { return nil }
        do {
            let dictionary = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
            return dictionary
        } catch {
            print("Error converting string to dictionary: \(error)")
            return nil
        }
    }
}

extension Dictionary {
    // Convert Dictionary to JSON string
    func toJSONString() -> String? {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: self, options: .prettyPrinted)
            let jsonString = String(data: jsonData, encoding: .utf8)
            return jsonString
        } catch {
            print("Error converting dictionary to string: \(error)")
            return nil
        }
    }
}

extension URLRequest {
    /// Returns the request body as a String, handling both httpBody and httpBodyStream
    func bodyAsString() -> String? {
        if let bodyData = self.httpBody {
            return String(data: bodyData, encoding: .utf8)
        } else if let stream = self.httpBodyStream {
            stream.open()
            defer { stream.close() }
            let bufferSize = 1024
            var buffer = [UInt8](repeating: 0, count: bufferSize)
            var data = Data()
            while stream.hasBytesAvailable {
                let read = stream.read(&buffer, maxLength: bufferSize)
                if read > 0 {
                    data.append(buffer, count: read)
                } else {
                    break
                }
            }
            return String(data: data, encoding: .utf8)
        } else {
            return nil
        }
    }
}

extension Color {
    init?(hex: String) {
        var sanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if sanitized.hasPrefix("#") {
            sanitized.removeFirst()
        }
        guard sanitized.count == 6 || sanitized.count == 8 else { return nil }

        var value: UInt64 = 0
        guard Scanner(string: sanitized).scanHexInt64(&value) else { return nil }

        let red, green, blue, alpha: Double
        if sanitized.count == 8 {
            red = Double((value & 0xFF00_0000) >> 24) / 255.0
            green = Double((value & 0x00FF_0000) >> 16) / 255.0
            blue = Double((value & 0x0000_FF00) >> 8) / 255.0
            alpha = Double(value & 0x0000_00FF) / 255.0
        } else {
            red = Double((value & 0xFF0000) >> 16) / 255.0
            green = Double((value & 0x00FF00) >> 8) / 255.0
            blue = Double(value & 0x0000FF) / 255.0
            alpha = 1.0
        }
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    var hexString: String {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return "#000000"
        }
        if alpha < 1.0 {
            return String(
                format: "#%02X%02X%02X%02X",
                Int(red * 255),
                Int(green * 255),
                Int(blue * 255),
                Int(alpha * 255)
            )
        }
        return String(
            format: "#%02X%02X%02X",
            Int(red * 255),
            Int(green * 255),
            Int(blue * 255)
        )
    }
}

enum LoadingScreenImageStore {
    private static let cacheDirectoryName = "Falcon/LoadingScreenTheme"
    private static let supportedExtensions = ["png", "jpg", "jpeg", "heic"]

    static func persistImage(_ image: UIImage, orientation: String) -> String? {
        guard let cachesURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return nil
        }

        let directoryURL = cachesURL.appendingPathComponent(cacheDirectoryName, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        } catch {
            return nil
        }

        let destinationURL = directoryURL.appendingPathComponent("\(orientation).png")
        let imageData = image.pngData() ?? image.jpegData(compressionQuality: 0.9)
        guard let imageData else { return nil }

        do {
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            try imageData.write(to: destinationURL, options: .atomic)
            return destinationURL.path
        } catch {
            return nil
        }
    }

    static func persistImage(from sourceURL: URL, orientation: String) -> String? {
        let didStartAccessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        guard let cachesURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return nil
        }

        let directoryURL = cachesURL.appendingPathComponent(cacheDirectoryName, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        } catch {
            return nil
        }

        let sourceExtension = sourceURL.pathExtension.lowercased()
        let fileExtension = supportedExtensions.contains(sourceExtension) ? sourceExtension : "png"
        let destinationURL = directoryURL.appendingPathComponent("\(orientation).\(fileExtension)")

        do {
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
            return destinationURL.path
        } catch {
            return nil
        }
    }

    static func previewImage(for source: Any?) -> UIImage? {
        if let image = source as? UIImage {
            return image
        }
        if let imageData = source as? Data {
            return UIImage(data: imageData)
        }
        if let byteArray = source as? [NSNumber] {
            let data = Data(byteArray.map { $0.uint8Value })
            return UIImage(data: data)
        }
        if let sourceURL = source as? URL, sourceURL.isFileURL {
            return UIImage(contentsOfFile: sourceURL.path)
        }
        guard let source = source as? String, !source.isBlank else { return nil }
        if source.hasPrefix("/") {
            return UIImage(contentsOfFile: source)
        }
        if let url = URL(string: source), url.isFileURL {
            return UIImage(contentsOfFile: url.path)
        }
        return UIImage(named: source)
    }

    static func displayName(for source: Any?) -> String {
        if source is UIImage {
            return "UIImage"
        }
        if source is Data {
            return "Image data"
        }
        if let byteArray = source as? [NSNumber] {
            return "Byte array (\(byteArray.count) bytes)"
        }
        guard let source = source as? String, !source.isBlank else {
            return "No image selected"
        }
        if source.hasPrefix("/") {
            return URL(fileURLWithPath: source).lastPathComponent
        }
        if let url = URL(string: source), url.isFileURL {
            return url.lastPathComponent
        }
        return source
    }

    static func sourceDescription(for source: Any?) -> String? {
        if let source = source as? URL {
            return source.absoluteString
        }
        if source is UIImage {
            return "UIImage"
        }
        if source is Data {
            return "Image data"
        }
        if let byteArray = source as? [NSNumber] {
            return "Byte array (\(byteArray.count) bytes)"
        }
        return source as? String
    }
}

extension UIApplication {
    var primaryAppIcon: UIImage? {
        guard
            let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
            let primaryIcon = icons["CFBundlePrimaryIcon"] as? [String: Any],
            let iconFiles = primaryIcon["CFBundleIconFiles"] as? [String],
            let lastIcon = iconFiles.last
        else {
            return nil
        }
        return UIImage(named: lastIcon)
    }
}
