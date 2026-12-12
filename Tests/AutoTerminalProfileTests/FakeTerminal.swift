@testable import AutoTerminalProfile

final class FakeTerminal: TerminalController {
	private(set) var appliedProfiles: [String] = []
	var defaultProfileName: String? = "Basic"
	var error: (any Error)?
	var installedProfiles = ["Basic", "Clear Dark", "Clear Light"]

	func defaultProfile() -> String? {
		defaultProfileName
	}

	func profiles() -> [String] {
		installedProfiles
	}

	func setProfile(_ profile: String) throws {
		if let error {
			throw error
		}

		defaultProfileName = profile
		appliedProfiles.append(profile)
	}
}
