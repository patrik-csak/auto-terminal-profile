import Testing

@testable import AutoTerminalProfile

struct ProfileTests {
	let directory = TemporaryDirectory()
	let terminal = FakeTerminal()

	private func saveProfiles() throws {
		try Configuration(profiles: [.dark: "Clear Dark", .light: "Clear Light"])
			.save(to: directory.configURL)
	}

	private func load() throws -> Configuration {
		try Configuration.load(from: [directory.configURL], defaultProfile: terminal.defaultProfile)
	}

	private func update(_ appearance: Appearance) throws {
		try updateProfile(for: appearance, terminal: terminal, configURLs: [directory.configURL])
	}

	private func set(_ profiles: [Appearance: String], currentAppearance: Appearance) throws {
		let config = try load()
		try setProfiles(
			profiles,
			in: config,
			terminal: terminal,
			configURL: directory.configURL,
			currentAppearance: currentAppearance,
			onSave: {}
		)
	}

	@Test(arguments: Appearance.allCases)
	func `set applies the current appearance and preserves the default for the other`(
		appearance: Appearance
	) throws {
		let profile = appearance == .dark ? "Clear Dark" : "Clear Light"
		let otherAppearance = appearance == .dark ? Appearance.light : Appearance.dark

		try set([appearance: profile], currentAppearance: appearance)
		try update(otherAppearance)

		#expect(try load().profiles == [appearance: profile, otherAppearance: "Basic"])
		#expect(terminal.appliedProfiles == [profile, "Basic"])
	}

	@Test func `set saves both profiles before applying the active one`() throws {
		let profiles: [Appearance: String] = [.dark: "Basic", .light: "Clear Light"]
		var saved: Configuration?

		try setProfiles(
			profiles,
			in: Configuration(),
			terminal: terminal,
			configURL: directory.configURL,
			currentAppearance: .light,
			onSave: {
				#expect(terminal.appliedProfiles.isEmpty)
				saved = try? load()
			}
		)

		#expect(saved?.profiles == profiles)
		#expect(terminal.appliedProfiles == ["Clear Light"])
	}

	@Test func `set keeps the saved profile if Terminal fails to apply it`() throws {
		try saveProfiles()
		terminal.error = AppError("Failed to switch")

		#expect(throws: AppError.self) {
			try set([.dark: "Basic"], currentAppearance: .dark)
		}
		#expect(try load().profiles[.dark] == "Basic")
		#expect(terminal.appliedProfiles.isEmpty)
	}

	@Test func `set rejects a missing profile before saving or applying it`() throws {
		try saveProfiles()
		#expect(throws: AppError.self) {
			try set([.light: "Nonexistent"], currentAppearance: .light)
		}
		#expect(try load().profiles == [.dark: "Clear Dark", .light: "Clear Light"])
		#expect(terminal.appliedProfiles.isEmpty)
	}

	@Test func `set saves an inactive appearance without applying it`() throws {
		try saveProfiles()
		try set([.dark: "Basic"], currentAppearance: .light)

		#expect(try load().profiles == [.dark: "Basic", .light: "Clear Light"])
		#expect(terminal.appliedProfiles.isEmpty)
	}

	@Test func `the picker allows no initial selection but update requires a profile`() throws {
		terminal.defaultProfileName = nil

		let config = try load()
		#expect(config.profiles[.dark] == nil)
		#expect(throws: AppError.self) {
			try update(.dark)
		}
		#expect(terminal.appliedProfiles.isEmpty)
	}

	@Test func `update applies the profile for the given appearance`() throws {
		try saveProfiles()
		try update(.dark)

		#expect(terminal.appliedProfiles == ["Clear Dark"])
	}

	@Test func `update falls back to Terminal's default profile`() throws {
		try update(.dark)

		#expect(terminal.appliedProfiles == ["Basic"])
	}

	@Test func `update throws when a saved configuration omits the requested appearance`() throws {
		try Configuration(profiles: [.dark: "Clear Dark"]).save(to: directory.configURL)

		#expect(throws: AppError.self) {
			try update(.light)
		}
		#expect(terminal.appliedProfiles.isEmpty)
	}

	@Test func `update throws when the configured profile no longer exists`() throws {
		try saveProfiles()
		terminal.installedProfiles = ["Basic"]

		#expect(throws: AppError.self) {
			try update(.dark)
		}
		#expect(terminal.appliedProfiles.isEmpty)
	}
}
