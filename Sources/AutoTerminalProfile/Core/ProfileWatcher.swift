import Foundation

@MainActor
struct ProfileWatcher {
	let terminal: any TerminalController
	var configURLs = Configuration.searchPaths
	let onError: (any Error) -> Void

	func run() {
		sync()
		let observation = Appearance.observeChanges { sync() }
		defer { observation.invalidate() }

		RunLoop.main.run()
	}

	func sync(for appearance: Appearance = .current()) {
		do {
			try updateProfile(for: appearance, terminal: terminal, configURLs: configURLs)
		} catch {
			onError(error)
		}
	}
}
