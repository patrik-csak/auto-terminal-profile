import Testing

@testable import AutoTerminalProfile

struct ProfileSwitcherTests {
	let terminal = FakeTerminal()
	let configStore = FakeConfigStore()

	init() {
		configStore.config.profiles = [.dark: "Clear Dark", .light: "Clear Light"]
	}

	func switcher(currentMode: Mode = .light) -> ProfileSwitcher {
		ProfileSwitcher(terminal: terminal, configStore: configStore, currentMode: { currentMode })
	}

	@Test func `update applies the profile for the given mode`() throws {
		try switcher(currentMode: .light).update(mode: .dark)

		#expect(terminal.appliedProfiles == ["Clear Dark"])
	}

	@Test func `update applies the profile for the current mode when no mode is given`() throws {
		try switcher(currentMode: .light).update()

		#expect(terminal.appliedProfiles == ["Clear Light"])
	}

	@Test func `update falls back to Terminal's default profile`() throws {
		configStore.config.profiles = [:]

		try switcher().update(mode: .dark)

		#expect(terminal.appliedProfiles == ["Basic"])
	}

	@Test func `update throws when the configured profile doesn't exist`() {
		terminal.installedProfiles = ["Basic"]

		#expect(throws: AppError.self) {
			try switcher().update(mode: .dark)
		}
		#expect(terminal.appliedProfiles.isEmpty)
	}

	@Test func `save merges profiles into the configuration`() throws {
		try switcher().save([.dark: "Basic"])

		#expect(configStore.config.profiles == [.dark: "Basic", .light: "Clear Light"])
	}

	@Test func `save throws without saving when a profile doesn't exist`() {
		#expect(throws: AppError.self) {
			try switcher().save([.dark: "Basic", .light: "Nonexistent"])
		}
		#expect(configStore.config.profiles == [.dark: "Clear Dark", .light: "Clear Light"])
	}

	@Test func `update(ifCurrentModeIn:) applies the profile if the current mode is in it`()
		throws
	{
		try switcher(currentMode: .dark).update(ifCurrentModeIn: [.dark])

		#expect(terminal.appliedProfiles == ["Clear Dark"])
	}

	@Test func `update(ifCurrentModeIn:) does nothing if the current mode isn't in it`() throws {
		try switcher(currentMode: .light).update(ifCurrentModeIn: [.dark])

		#expect(terminal.appliedProfiles.isEmpty)
	}
}
