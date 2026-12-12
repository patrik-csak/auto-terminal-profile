import Testing

@testable import AutoTerminalProfile

@MainActor
struct ProfileWatcherTests {
	let directory = TemporaryDirectory()
	let terminal = FakeTerminal()

	init() throws {
		try Configuration(profiles: [.dark: "Clear Dark", .light: "Clear Light"])
			.save(to: directory.configURL)
	}

	func makeWatcher(onError: @escaping (any Error) -> Void = { Issue.record($0) })
		-> ProfileWatcher
	{
		ProfileWatcher(terminal: terminal, configURLs: [directory.configURL], onError: onError)
	}

	@Test func `sync picks up configuration changes without restarting`() throws {
		let watcher = makeWatcher()
		watcher.sync(for: .dark)
		try Configuration(profiles: [.dark: "Basic"]).save(to: directory.configURL)
		watcher.sync(for: .dark)

		#expect(terminal.appliedProfiles == ["Clear Dark", "Basic"])
	}

	@Test func `sync reads and applies the current appearance every time`() {
		let watcher = makeWatcher()
		watcher.sync(for: .light)
		watcher.sync(for: .light)
		watcher.sync(for: .dark)

		#expect(terminal.appliedProfiles == ["Clear Light", "Clear Light", "Clear Dark"])
	}

	@Test func `sync reports errors and retries on the next call`() {
		var errors: [any Error] = []

		terminal.error = AppError("Failed")
		let watcher = makeWatcher { errors.append($0) }
		watcher.sync(for: .dark)
		terminal.error = nil
		watcher.sync(for: .dark)

		#expect(errors.count == 1)
		#expect(terminal.appliedProfiles == ["Clear Dark"])
	}
}
