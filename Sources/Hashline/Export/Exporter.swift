import AppKit
import HashlineCore
import UniformTypeIdentifiers

/// What a document can be exported to.
enum ExportFormat: Hashable, CaseIterable {
    case markdown, html, pdf, png

    var title: String {
        switch self {
        case .markdown: "Markdown"
        case .html: "HTML"
        case .pdf: "PDF"
        case .png: String(localized: "PNG Image")
        }
    }

    var fileExtension: String {
        switch self {
        case .markdown: "md"
        case .html: "html"
        case .pdf: "pdf"
        case .png: "png"
        }
    }

    var identifier: String { fileExtension }

    init?(identifier: String) {
        guard let format = Self.allCases.first(where: { $0.identifier == identifier }) else { return nil }
        self = format
    }

    var contentType: UTType {
        self == .markdown ? .markdown : UTType(filenameExtension: fileExtension) ?? .data
    }
}

/// File ▸ Export: Markdown, and HTML, PDF and PNG from the same renderer as the preview.
@MainActor
enum Exporter {
    private static let lastFormatKey = "lastExportFormat"

    /// Asks where to save (with a format menu when `format` is nil, ⇧⌘E) and exports.
    static func export(_ session: EditorSession, format: ExportFormat?) {
        guard let window = session.textView?.window else { return }
        let last = UserDefaults.standard.string(forKey: lastFormatKey).flatMap(ExportFormat.init(identifier:))
        var chosen = format ?? last ?? .pdf
        let baseName = session.documentURL?.deletingPathExtension().lastPathComponent ?? "Untitled"
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false
        panel.nameFieldStringValue = baseName + "." + chosen.fileExtension
        panel.allowedContentTypes = [chosen.contentType]
        if let folder = session.documentURL?.deletingLastPathComponent() { panel.directoryURL = folder }
        var accessory: FormatAccessory?
        if format == nil {
            let view = FormatAccessory(selected: chosen) { newFormat in
                chosen = newFormat
                panel.allowedContentTypes = [newFormat.contentType]
                let name = (panel.nameFieldStringValue as NSString).deletingPathExtension
                panel.nameFieldStringValue = name + "." + newFormat.fileExtension
            }
            panel.accessoryView = view.view
            accessory = view
        }
        panel.beginSheetModal(for: window) { response in
            _ = accessory
            guard response == .OK, let url = panel.url else { return }
            MainActor.assumeIsolated {
                UserDefaults.standard.set(chosen.identifier, forKey: lastFormatKey)
                Task { await run(session, format: chosen, to: url, window: window) }
            }
        }
    }

    static func run(_ session: EditorSession, format: ExportFormat, to url: URL, window: NSWindow) async {
        let signpost = Performance.signposter.beginInterval("Export")
        let started = ContinuousClock.now
        let progress = ProgressSheet(title: String(localized: "Exporting as \(format.title)…"), window: window)
        defer { progress.close() }
        do {
            let input = try Input(session)
            switch format {
            case .markdown: try writeMarkdown(input, to: url)
            case .html: try await writeHTML(input, to: url)
            case .pdf: try await writePDF(input, to: url)
            case .png: try await writePNG(input, to: url)
            }
            let elapsed = (ContinuousClock.now - started).milliseconds
            Performance.logger.notice(
                "Export \(format.identifier, privacy: .public): \(elapsed, format: .fixed(precision: 0)) ms")
        } catch {
            Performance.logger.error("Export failed: \(error.localizedDescription, privacy: .public)")
            let alert = NSAlert(error: error)
            alert.messageText = String(localized: "The document could not be exported as \(format.title).")
            alert.informativeText = error.localizedDescription
            alert.beginSheetModal(for: window, completionHandler: nil)
        }
        Performance.signposter.endInterval("Export", signpost)
    }

    /// A consistent copy of what is exported, taken on the main actor.
    @MainActor
    private struct Input {
        let text: NSString
        let blocks: [MarkdownBlock]
        let documentURL: URL?
        let title: String

        init(_ session: EditorSession) throws {
            guard let blocks = session.highlighter?.blockMap?.blocks else { throw CocoaError(.fileReadUnknown) }
            text = NSString(string: session.document.textStorage.string)
            self.blocks = blocks
            documentURL = session.documentURL
            title = ExportDocument.title(text: text, blocks: blocks,
                                         fallback: documentURL?.deletingPathExtension().lastPathComponent ?? "Untitled")
        }

        /// The page: `forScreen` resolves local images through the app (off-screen rendering);
        /// otherwise image paths stay as written.
        func page(forScreen: Bool, diagrams: [String: String] = [:]) -> String {
            var options = PreviewController.options(.export, documentURL: documentURL, text: text)
            options.resolveImages = forScreen
            options.diagrams = diagrams
            var body = ExportDocument.body(blocks: blocks, text: text, options: options)
            // Off-screen pages never scroll, so lazy images would never load.
            if forScreen { body = body.replacingOccurrences(of: " loading=\"lazy\"", with: "") }
            return ExportDocument.html(body: body, title: title, stylesheet: Exporter.stylesheet(for: body),
                                       language: Locale.current.language.languageCode?.identifier ?? "en")
        }

        var hasDiagrams: Bool { ExportDocument.containsDiagrams(blocks) }
        var outline: [OutlineItem] { DocumentOutline.items(in: blocks, text: text) }
    }

    // MARK: Formats

    /// A copy of the document as it is in the editor (UTF-8, line endings as written).
    private static func writeMarkdown(_ input: Input, to url: URL) throws {
        try Data((input.text as String).utf8).write(to: url, options: .atomic)
    }

    private static func writeHTML(_ input: Input, to url: URL) async throws {
        var diagrams: [String: String] = [:]
        if input.hasDiagrams {
            let page = ExportPage()
            try await page.load(input.page(forScreen: true))
            diagrams = await page.renderDiagrams()
        }
        try Data(input.page(forScreen: false, diagrams: diagrams).utf8).write(to: url, options: .atomic)
    }

    private static func renderedPage(_ input: Input) async throws -> ExportPage {
        let page = ExportPage()
        try await page.load(input.page(forScreen: true))
        if input.hasDiagrams { _ = await page.renderDiagrams() }
        return page
    }

    private static func writePDF(_ input: Input, to url: URL) async throws {
        // The print system writes into a file of our own; the result is then moved to the chosen place.
        let temporary = FileManager.default.temporaryDirectory.appendingPathComponent("export-\(UUID().uuidString).pdf")
        defer { try? FileManager.default.removeItem(at: temporary) }
        let page = try await renderedPage(input)
        try await page.writePDF(to: temporary, title: input.title, outline: input.outline)
        try replaceItem(at: url, with: temporary)
    }

    private static func writePNG(_ input: Input, to url: URL) async throws {
        let page = try await renderedPage(input)
        try await page.pngData().write(to: url, options: .atomic)
    }

    private static func replaceItem(at url: URL, with source: URL) throws {
        let data = try Data(contentsOf: source)
        try data.write(to: url, options: .atomic)
    }

    // MARK: Styles

    static func stylesheet(for body: String) -> String {
        func css(_ name: String) -> String {
            Bundle.main.url(forResource: name, withExtension: "css")
                .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
        }
        // Exports are for paper and other screens: always the chosen light theme.
        var sheet = ThemeStore.shared.theme(dark: false).css + """

            pre code.hljs { background: transparent; padding: 0; }
            .math-display { overflow-x: auto; margin: 1em 0; }
            .mermaid-diagram svg { max-width: 100%; height: auto; }
            :not(svg) > svg:not(.katex svg) { max-width: 100%; height: auto; }
            .mermaid-diagram[data-rendered="true"] > pre { display: none; }
            .front-matter { display: none; }
            .footnote { font-size: 0.85em; opacity: 0.85; }
            .task-list-item { list-style: none; }
            .task-list-item > input[type=checkbox] { margin: 0 0.4em 0 -1.35em; vertical-align: middle; }
            @media print {
                body { max-width: none; }
                pre, blockquote, table, img, svg, .math-display { break-inside: avoid; }
                h1, h2, h3, h4, h5, h6 { break-after: avoid; }
                a { color: inherit; }
            }

            """
        if body.contains("class=\"katex") { sheet += css("katex-inline") }
        return sheet
    }
}

/// The format menu under the save panel (⇧⌘E).
@MainActor
private final class FormatAccessory: NSObject {
    let view: NSView
    private let popUp: NSPopUpButton
    private let onChange: (ExportFormat) -> Void

    init(selected: ExportFormat, onChange: @escaping (ExportFormat) -> Void) {
        self.onChange = onChange
        popUp = NSPopUpButton(frame: .zero, pullsDown: false)
        for format in ExportFormat.allCases {
            popUp.addItem(withTitle: format.title)
            popUp.lastItem?.representedObject = format.identifier
        }
        popUp.selectItem(withTitle: selected.title)
        let label = NSTextField(labelWithString: String(localized: "Format:"))
        let stack = NSStackView(views: [label, popUp])
        stack.edgeInsets = NSEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        view = stack
        super.init()
        popUp.target = self
        popUp.action = #selector(changed(_:))
    }

    @objc private func changed(_ sender: NSPopUpButton) {
        guard let identifier = sender.selectedItem?.representedObject as? String,
              let format = ExportFormat(identifier: identifier) else { return }
        onChange(format)
    }
}

/// “Exporting…” sheet, shown only when an export takes longer than a moment (long PDFs).
@MainActor
private final class ProgressSheet {
    private var sheet: NSWindow?
    private var task: Task<Void, Never>?

    init(title: String, window: NSWindow) {
        task = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard let self, !Task.isCancelled else { return }
            let sheet = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 320, height: 80), styleMask: [.titled],
                                 backing: .buffered, defer: false)
            let indicator = NSProgressIndicator()
            indicator.style = .bar
            indicator.isIndeterminate = true
            indicator.startAnimation(nil)
            let stack = NSStackView(views: [NSTextField(labelWithString: title), indicator])
            stack.orientation = .vertical
            stack.alignment = .leading
            stack.edgeInsets = NSEdgeInsets(top: 16, left: 20, bottom: 16, right: 20)
            indicator.widthAnchor.constraint(equalToConstant: 280).isActive = true
            sheet.contentView = stack
            window.beginSheet(sheet, completionHandler: nil)
            self.sheet = sheet
        }
    }

    func close() {
        task?.cancel()
        if let sheet { sheet.sheetParent?.endSheet(sheet) }
        sheet = nil
    }
}
