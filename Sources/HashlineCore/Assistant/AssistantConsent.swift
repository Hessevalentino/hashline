import Foundation

/// The user's consent to send text to a cloud provider (App Review 5.1.2(i)): asked once per
/// provider before the first message. A local server keeps the text on the user's machine.
public enum AssistantConsent {
    private static func key(for provider: AssistantProvider) -> String {
        "assistantConsent." + provider.rawValue
    }

    public static func isGranted(for provider: AssistantProvider, in defaults: UserDefaults = .standard) -> Bool {
        provider.isLocal || defaults.bool(forKey: key(for: provider))
    }

    public static func grant(for provider: AssistantProvider, in defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: key(for: provider))
    }

    public static func revoke(for provider: AssistantProvider, in defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key(for: provider))
    }

    public static func hasAnyGranted(in defaults: UserDefaults = .standard) -> Bool {
        AssistantProvider.allCases.contains { !$0.isLocal && defaults.bool(forKey: key(for: $0)) }
    }

    public static func revokeAll(in defaults: UserDefaults = .standard) {
        for provider in AssistantProvider.allCases { revoke(for: provider, in: defaults) }
    }
}
