import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// Whether Hashline opens Markdown files from the Finder, and the one call that makes it so.
enum DefaultApp {
    private static let markdown = UTType(importedAs: "net.daringfireball.markdown")

    /// Launch Services keys handlers by bundle identifier, so any copy of Hashline counts.
    static var isDefault: Bool {
        guard let url = NSWorkspace.shared.urlForApplication(toOpen: markdown) else { return false }
        return Bundle(url: url)?.bundleIdentifier == Bundle.main.bundleIdentifier
    }

    /// Returns whether Hashline is the default afterwards (macOS may refuse or ask the user).
    static func makeDefault() async -> Bool {
        do {
            try await NSWorkspace.shared.setDefaultApplication(at: Bundle.main.bundleURL, toOpen: markdown)
        } catch {
            Performance.logger.error("Default app: \(error.localizedDescription, privacy: .public)")
        }
        return isDefault
    }
}

struct DefaultAppSettings: View {
    @State private var isDefault = DefaultApp.isDefault
    @State private var failed = false

    var body: some View {
        Section("Markdown Files") {
            if isDefault {
                Label("Hashline opens Markdown files", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.secondary)
            } else {
                Button("Make Hashline the Default for Markdown") {
                    Task {
                        isDefault = await DefaultApp.makeDefault()
                        failed = !isDefault
                    }
                }
            }
            if failed {
                Text("""
                    macOS did not make the change. In the Finder select a Markdown file, press ⌘I, choose \
                    Hashline under Open With and click Change All.
                    """)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
