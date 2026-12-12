/// Keeps the Terminal profile in sync with the system appearance
@MainActor
final class Watcher {
	private let switcher: ProfileSwitcher
	private let log: (String) -> Void
	private let onError: (any Error) -> Void
	private var mode: Mode?

	init(
		switcher: ProfileSwitcher,
		log: @escaping (String) -> Void = printNow,
		onError: @escaping (any Error) -> Void = printError
	) {
		self.switcher = switcher
		self.log = log
		self.onError = onError
	}

	/// Applies the profile for the current mode if the mode changed since the last call
	func sync() {
		let mode = switcher.currentMode()

		guard mode != self.mode else {
			log("Still in \(mode) mode")
			return
		}

		self.mode = mode

		do {
			log("Switched to “\(try switcher.update(mode: mode))” for \(mode) mode")
		} catch {
			onError(error)
		}
	}
}
