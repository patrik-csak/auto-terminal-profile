import Foundation

/// System appearance
enum Appearance {
	/// The current system appearance mode
	static func currentMode() -> Mode {
		Mode(interfaceStyle: UserDefaults.standard.string(forKey: "AppleInterfaceStyle"))
	}

	/// Calls `handler` whenever the system appearance changes. Requires the main run loop to be
	/// running.
	static func observeChanges(_ handler: @escaping @MainActor @Sendable () -> Void) {
		_ = DistributedNotificationCenter.default().addObserver(
			forName: Notification.Name("AppleInterfaceThemeChangedNotification"),
			object: nil,
			queue: .main
		) { _ in
			MainActor.assumeIsolated(handler)
		}
	}
}
