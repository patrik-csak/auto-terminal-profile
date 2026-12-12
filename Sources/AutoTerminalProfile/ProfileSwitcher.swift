/// Switches the Terminal profile to match the system appearance
struct ProfileSwitcher {
	var terminal: any TerminalControlling = Terminal()
	var configStore: any ConfigStoring = ConfigFile.default
	var currentMode: () -> Mode = Appearance.currentMode

	/// The configured profile for `mode`, or Terminal's default profile if none is configured
	func profile(for mode: Mode) throws -> String {
		if let profile = try configStore.load().profiles[mode] {
			return profile
		}

		guard let profile = terminal.defaultProfile() else {
			throw AppError("No profile configured for \(mode) mode")
		}

		return profile
	}

	/// Applies the profile for `mode`, or for the current mode if `mode` is `nil`
	///
	/// - Returns: The applied profile
	@discardableResult
	func update(mode: Mode? = nil) throws -> String {
		let profile = try profile(for: mode ?? currentMode())

		try validate(profile)
		try terminal.setProfile(profile)

		return profile
	}

	/// Applies the profile for the current mode if it's one of `modes`
	func update(ifCurrentModeIn modes: some Sequence<Mode>) throws {
		let mode = currentMode()

		if modes.contains(mode) {
			try update(mode: mode)
		}
	}

	/// Saves `profiles` to the configuration
	func save(_ profiles: [Mode: String]) throws {
		for profile in profiles.values {
			try validate(profile)
		}

		var config = try configStore.load()
		config.profiles.merge(profiles) { $1 }
		try configStore.save(config)
	}

	private func validate(_ profile: String) throws {
		let profiles = terminal.profiles()

		guard profiles.contains(profile) else {
			throw AppError(
				"Terminal has no profile named “\(profile)”. Available profiles: "
					+ profiles.joined(separator: ", ")
			)
		}
	}
}
