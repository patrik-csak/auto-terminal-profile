import Testing

@testable import AutoTerminalProfile

@MainActor
struct WatcherTests {
	let terminal = FakeTerminal()
	let configStore = FakeConfigStore()

	init() {
		configStore.config.profiles = [.dark: "Clear Dark", .light: "Clear Light"]
	}

	func watcher(
		currentMode: @escaping () -> Mode,
		onError: @escaping (any Error) -> Void = { _ in }
	) -> Watcher {
		Watcher(
			switcher: ProfileSwitcher(
				terminal: terminal,
				configStore: configStore,
				currentMode: currentMode
			),
			log: { _ in },
			onError: onError
		)
	}

	@Test func `sync applies the profile for the current mode`() {
		watcher(currentMode: { .dark }).sync()

		#expect(terminal.appliedProfiles == ["Clear Dark"])
	}

	@Test func `sync only applies the profile when the mode changes`() {
		var mode = Mode.light
		let watcher = watcher(currentMode: { mode })

		watcher.sync()
		watcher.sync()
		mode = .dark
		watcher.sync()
		watcher.sync()

		#expect(terminal.appliedProfiles == ["Clear Light", "Clear Dark"])
	}

	@Test func `sync reports errors instead of throwing`() {
		var errors: [any Error] = []
		terminal.error = AppError("Failed")

		watcher(currentMode: { .dark }, onError: { errors.append($0) }).sync()

		#expect(errors.count == 1)
	}
}
