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
    /// The controller holds its delegate weakly.
    @ObservationIgnored private let relaunchDelegate: RelaunchDelegate
    @ObservationIgnored private let controller: SPUStandardUpdaterController
    @ObservationIgnored private var observation: NSKeyValueObservation?

    private init() {
        let delegate = RelaunchDelegate()
        relaunchDelegate = delegate
        controller = SPUStandardUpdaterController(
            startingUpdater: false, updaterDelegate: delegate, userDriverDelegate: nil)
    }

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

private final class RelaunchDelegate: NSObject, SPUUpdaterDelegate {
    func updaterWillRelaunchApplication(_ updater: SPUUpdater) {
        RelaunchState.keepWindowsOnce()
    }
}

/// An update quits the app in the middle of work: the launch that follows reopens the same
/// documents, whatever “Close windows when quitting an application” says. An ordinary quit still
/// follows the system setting.
enum RelaunchState {
    private static let systemKey = "NSQuitAlwaysKeepsWindows"
    private static let markerKey = "restoresWindowsAfterUpdate"

    static func keepWindowsOnce() {
        let defaults = UserDefaults.standard
        let own = Bundle.main.bundleIdentifier.flatMap { defaults.persistentDomain(forName: $0) }
        // Someone who set the key for Hashline themselves keeps their choice.
        guard own?[systemKey] == nil else { return }
        defaults.set(true, forKey: systemKey)
        defaults.set(true, forKey: markerKey)
    }

    /// Called at launch, after AppKit has decided what to restore.
    static func clear() {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: markerKey) else { return }
        defaults.removeObject(forKey: systemKey)
        defaults.removeObject(forKey: markerKey)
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
