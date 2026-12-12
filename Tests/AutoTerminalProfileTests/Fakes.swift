@testable import AutoTerminalProfile

final class FakeTerminal: TerminalControlling {
	var installedProfiles = ["Basic", "Clear Dark", "Clear Light"]
	var defaultProfileName: String? = "Basic"
	var error: (any Error)?
	private(set) var appliedProfiles: [String] = []

	func profiles() -> [String] {
		installedProfiles
	}

	func defaultProfile() -> String? {
		defaultProfileName
	}

	func setProfile(_ profile: String) throws {
		if let error {
			throw error
		}

		appliedProfiles.append(profile)
	}
}

final class FakeConfigStore: ConfigStoring {
	var config = Config()

	func load() throws -> Config {
		config
	}

	func save(_ config: Config) throws {
		self.config = config
	}
}
