import Foundation
import UIKit

enum SharedImportStore {
    static func savePendingImage(_ image: UIImage) throws {
        guard let data = image.jpegData(compressionQuality: 0.9) else {
            throw ImportError.encodingFailed
        }
        try savePendingImageData(data)
    }

    static func savePendingImageData(_ data: Data) throws {
        var wrote = false
        if let url = pendingFileURL() {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: url, options: [.atomic])
            wrote = true
        }

        if let defaults = UserDefaults(suiteName: AppGroup.identifier) {
            defaults.set(true, forKey: AppGroup.pendingFlagKey)
            defaults.set(data, forKey: "pendingImportJPEG")
            wrote = true
        }

        UIPasteboard.general.setData(data, forPasteboardType: "public.jpeg")
        UIPasteboard.general.image = UIImage(data: data)
        UserDefaults.standard.set(true, forKey: AppGroup.pendingFlagKey)

        if !wrote {
            let fallback = fallbackFileURL()
            try data.write(to: fallback, options: [.atomic])
        }
    }

    static func loadPendingImage() -> UIImage? {
        if let url = pendingFileURL(), let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
            return image
        }
        if let defaults = UserDefaults(suiteName: AppGroup.identifier),
           let data = defaults.data(forKey: "pendingImportJPEG"),
           let image = UIImage(data: data) {
            return image
        }
        if let data = try? Data(contentsOf: fallbackFileURL()), let image = UIImage(data: data) {
            return image
        }
        if let image = UIPasteboard.general.image {
            return image
        }
        if let data = UIPasteboard.general.data(forPasteboardType: "public.jpeg"), let image = UIImage(data: data) {
            return image
        }
        return nil
    }

    static func hasPendingImport() -> Bool {
        if let url = pendingFileURL(), FileManager.default.fileExists(atPath: url.path) {
            return true
        }
        if UserDefaults(suiteName: AppGroup.identifier)?.bool(forKey: AppGroup.pendingFlagKey) == true {
            return true
        }
        return UserDefaults.standard.bool(forKey: AppGroup.pendingFlagKey)
    }

    static func clearPendingImage() {
        if let url = pendingFileURL() {
            try? FileManager.default.removeItem(at: url)
        }
        try? FileManager.default.removeItem(at: fallbackFileURL())
        if let defaults = UserDefaults(suiteName: AppGroup.identifier) {
            defaults.set(false, forKey: AppGroup.pendingFlagKey)
            defaults.removeObject(forKey: "pendingImportJPEG")
        }
        UserDefaults.standard.set(false, forKey: AppGroup.pendingFlagKey)
    }

    private static func pendingFileURL() -> URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: AppGroup.identifier)?
            .appendingPathComponent(AppGroup.pendingImageFileName)
    }

    private static func fallbackFileURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(AppGroup.pendingImageFileName)
    }

    enum ImportError: Error {
        case encodingFailed
    }
}
