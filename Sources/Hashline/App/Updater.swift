#if HASHLINE_WEB
import AppKit
import Observation
import Sparkle
import SwiftUI

/// Updates of the build from the website (ADR 0022): the feed and the public key are in
/// Support/Web-Info.plist. The App Store build does not compile this file. Development and test
/// builds never check: they would replace themselves with a release.
@MainActor
@Observable
final class Updater {
    static let shared = Updater()

    private(set) var canCheckForUpdates = false
    /// Sparkle keeps the value: a copy here would be stored as the user's choice at launch.
    var automaticallyChecks: Bool {
        get {
            access(keyPath: \.automaticallyChecks)
            return controller.updater.automaticallyChecksForUpdates
        }
        set {
            withMutation(keyPath: \.automaticallyChecks) {
                controller.updater.automaticallyChecksForUpdates = newValue
            }
        }
    }
    @ObservationIgnored private let controller = SPUStandardUpdaterController(
        startingUpdater: false, updaterDelegate: nil, userDriverDelegate: nil)
    @ObservationIgnored private var observation: NSKeyValueObservation?

    static var isEnabled: Bool {
        #if DEBUG || HASHLINE_TEST_HOOKS
        false
        #else
        true
        #endif
    }

    /// Asks the website once per launch; Sparkle then asks daily. Nothing new stays silent.
    func start() {
        guard Self.isEnabled else { return }
        let updater = controller.updater
        controller.startUpdater()
        observation = updater.observe(\.canCheckForUpdates, options: [.initial, .new]) { [weak self] updater, _ in
            let value = updater.canCheckForUpdates
            MainActor.assumeIsolated { self?.canCheckForUpdates = value }
        }
        if updater.automaticallyChecksForUpdates { updater.checkForUpdatesInBackground() }
    }

    func checkForUpdates() {
        guard Self.isEnabled else { return }
        controller.checkForUpdates(nil)
    }
}

/// Hashline ▸ Check for Updates…
struct UpdateCommand: View {
    private let updater = Updater.shared

    var body: some View {
        Button("Check for Updates…") { updater.checkForUpdates() }
            .disabled(!updater.canCheckForUpdates)
    }
}

/// The switch in Settings ▸ General.
struct UpdateSettings: View {
    @Bindable private var updater = Updater.shared

    var body: some View {
        Section("Updates") {
            Toggle("Automatically check for updates", isOn: $updater.automaticallyChecks)
            Text("Hashline asks hashline.hesse.works for a new version after launch and once a day.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
#endif
