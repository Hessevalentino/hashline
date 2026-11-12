import AppKit
import HashlineCore
import UniformTypeIdentifiers

enum ImageSettings {
    static let perDocumentFolderKey = "imagesPerDocumentFolder"
    /// Remote images in the preview reveal to their server that the document was opened.
    static let loadsRemoteImagesKey = "loadsRemoteImages"

    static var loadsRemoteImages: Bool {
        let defaults = UserDefaults.standard
        // bool(forKey:) also reads "NO" from launch arguments, which `as? Bool` would not.
        return defaults.object(forKey: loadsRemoteImagesKey) == nil || defaults.bool(forKey: loadsRemoteImagesKey)
    }
}

/// Images dropped or pasted into the editor: copied next to the document and linked relatively.
@MainActor
enum ImageInsertion {
    /// Whether the pasteboard carries images (files or image data) rather than text.
    static func hasImages(_ pasteboard: NSPasteboard) -> Bool {
        !imageFiles(pasteboard).isEmpty
            || (pasteboard.string(forType: .string) == nil && pasteboard.canReadItem(withDataConformingToTypes:
                [UTType.png.identifier, UTType.tiff.identifier, UTType.jpeg.identifier]))
    }

    static func imageFiles(_ pasteboard: NSPasteboard) -> [URL] {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [
            .urlReadingFileURLsOnly: true,
            .urlReadingContentsConformToTypes: [UTType.image.identifier],
        ]
        return pasteboard.readObjects(forClasses: [NSURL.self], options: options) as? [URL] ?? []
    }

    /// Copies the pasteboard's images into the assets folder and returns Markdown links, one per line.
    /// Returns nil (after telling the user why) when the document is unsaved or access is refused.
    static func insertMarkdown(from pasteboard: NSPasteboard, documentURL: URL?, lineEnding: String,
                               window: NSWindow?) -> String? {
        guard let documentURL else {
            Performance.logger.notice("Image insertion: document not saved")
            let alert = NSAlert()
            alert.messageText = String(localized: "Save the document first")
            alert.informativeText = String(
                localized: "Images are copied next to the document, so it needs a place on disk.")
            alert.runModal()
            return nil
        }
        let perDocument = UserDefaults.standard.bool(forKey: ImageSettings.perDocumentFolderKey)
        let assets = ImageLinks.assetsFolder(for: documentURL, perDocument: perDocument)
        guard ensureAccess(to: assets, documentURL: documentURL) else {
            Performance.logger.notice("Image insertion: no access to \(assets.path, privacy: .public)")
            return nil
        }

        var copied: [URL] = []
        do {
            try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
            let files = imageFiles(pasteboard)
            if files.isEmpty, let png = pngData(from: pasteboard) {
                let name = "image-\(Self.timestamp()).png"
                let target = LibraryIndex.uniqueURL(for: name, in: assets)
                try png.write(to: target)
                copied.append(target)
            } else {
                copied = try LibraryIndex.importFiles(files, into: assets)
            }
        } catch {
            NSAlert(error: error).runModal()
            return nil
        }
        let links = copied.map { file in
            let name = file.deletingPathExtension().lastPathComponent
            return "![\(name)](\(ImageLinks.relativeLink(from: documentURL, to: file)))"
        }
        return links.joined(separator: lineEnding)
    }

    /// Writing next to the document needs its folder (sandbox); ask once, remembered afterwards.
    static func ensureAccess(to assets: URL, documentURL: URL) -> Bool {
        let access = FolderAccess.shared
        if access.canAccess(assets) { return true }
        let folder = documentURL.deletingLastPathComponent()
        let message = "Hashline stores images in “\(assets.lastPathComponent)” next to your document. "
            + "Allow access to this folder."
        guard let granted = access.requestAccess(to: folder, message: message) else { return false }
        return FolderAccess.isAccessible(assets, roots: [granted]) || access.canAccess(assets)
    }

    private static func pngData(from pasteboard: NSPasteboard) -> Data? {
        if let png = pasteboard.data(forType: .png) { return png }
        let jpeg = NSPasteboard.PasteboardType(UTType.jpeg.identifier)
        guard let data = pasteboard.data(forType: .tiff) ?? pasteboard.data(forType: jpeg),
              let bitmap = NSBitmapImageRep(data: data) else { return nil }
        return bitmap.representation(using: .png, properties: [:])
    }

    private static func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: .now)
    }
}
