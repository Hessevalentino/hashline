#if DEBUG || HASHLINE_TEST_HOOKS
import AppKit
import HashlineCore

/// Smaller launch-argument hooks of `UITestSupport` (described there).
extension UITestSupport {
    func startShowcaseHook(_ defaults: UserDefaults) {
        if defaults.bool(forKey: "HashlineShowcase") {
            // Screenshots for the README: the window floats visible (WebKit does not paint covered
            // windows) without activating the app, so it never takes the keyboard focus.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(2))
                // `-HashlineShowcaseSize 1440x900` also sizes the window, on the sharpest screen.
                let size = (defaults.string(forKey: "HashlineShowcaseSize") ?? "").split(separator: "x")
                    .compactMap { Double($0) }
                let screen = NSScreen.screens.max { $0.backingScaleFactor < $1.backingScaleFactor }
                for window in NSApp.windows where window.isVisible && window.contentView != nil {
                    if size.count == 2, let origin = screen?.visibleFrame.origin {
                        window.setFrame(NSRect(x: origin.x + 20, y: origin.y + 20, width: size[0], height: size[1]),
                                        display: true)
                    }
                    window.level = .floating
                    window.orderFrontRegardless()
                }
            }
        }
    }

    func startDefaultAppHook(_ defaults: UserDefaults) {
        if defaults.bool(forKey: "HashlineDefaultAppTest") {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(3))
                let before = DefaultApp.isDefault
                let after = await DefaultApp.makeDefault()
                let html = PlainTextRenderer.richHTML(from: "# Title\n\nSome **bold** text.\n\n| a |\n|---|\n| 1 |\n")
                let size = EditorTextView.rtf(fromHTML: html)?.count ?? -1
                let themes = ThemeStore.shared.themes.filter { $0.id.hasPrefix("GitHub") }.map(\.id)
                Performance.logger.notice(
                    "Default app test: before \(before) after \(after) rtf \(size) themes \(themes, privacy: .public)")
            }
        }
    }

    /// `-HashlineRelaunchTest update` quits the way an update does: the next launch, started
    /// without arguments, must show the same documents. `plain` is the control, an ordinary quit.
    func startRelaunchHook(_ defaults: UserDefaults) {
        #if HASHLINE_WEB
        if let kind = defaults.string(forKey: "HashlineRelaunchTest") {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(4))
                if kind == "update" { RelaunchState.keepWindowsOnce() }
                NSApp.terminate(nil)
            }
        }
        #endif
    }

    func startSmallHooks(_ defaults: UserDefaults) {
        startShowcaseHook(defaults)
        startDefaultAppHook(defaults)
        startRelaunchHook(defaults)
    }
}
#endif
