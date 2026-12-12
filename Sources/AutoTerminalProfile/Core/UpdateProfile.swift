import Foundation

func updateProfile(
	for appearance: Appearance,
	terminal: any TerminalController,
	configURLs: [URL] = Configuration.searchPaths
) throws {
	let config = try Configuration.load(from: configURLs, defaultProfile: terminal.defaultProfile)
	let profile = try config.profile(for: appearance)

	try terminal.validateProfile(profile)
	try terminal.setProfile(profile)
}
