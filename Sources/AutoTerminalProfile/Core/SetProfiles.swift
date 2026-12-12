import Foundation

func setProfiles(
	_ profiles: [Appearance: String],
	in configuration: Configuration,
	terminal: any TerminalController,
	configURL: URL = Configuration.fileURL,
	currentAppearance: Appearance = .current(),
	onSave: () -> Void
) throws {
	var config = configuration

	for (appearance, profile) in profiles {
		try terminal.validateProfile(profile)
		config.profiles[appearance] = profile
	}

	try config.save(to: configURL)
	onSave()

	if let profile = profiles[currentAppearance] {
		try terminal.setProfile(profile)
	}
}
