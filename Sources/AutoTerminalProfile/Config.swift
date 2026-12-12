import Foundation

/// User configuration
struct Config: Codable, Equatable {
	/// Terminal profile name for each appearance mode
	var profiles: [Mode: String] = [:]
}

/// Loads and saves the configuration
protocol ConfigStoring {
	func load() throws -> Config
	func save(_ config: Config) throws
}

/// Stores the configuration in a JSON file
struct ConfigFile: ConfigStoring {
	static let `default` = ConfigFile(
		url: .applicationSupportDirectory.appending(path: "auto-terminal-profile/config.json"),
		// Written by version 8 and earlier
		legacyURL: .homeDirectory.appending(
			path: "Library/Preferences/auto-terminal-profile-nodejs/config.json"
		)
	)

	var url: URL

	/// File to load from when `url` doesn't exist yet
	var legacyURL: URL?

	func load() throws -> Config {
		let existingURL = [url, legacyURL]
			.compactMap { $0 }
			.first { FileManager.default.fileExists(atPath: $0.path(percentEncoded: false)) }

		guard let existingURL else {
			return Config()
		}

		return try JSONDecoder().decode(Config.self, from: Data(contentsOf: existingURL))
	}

	func save(_ config: Config) throws {
		let encoder = JSONEncoder()
		encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

		try FileManager.default.createDirectory(
			at: url.deletingLastPathComponent(),
			withIntermediateDirectories: true
		)
		try encoder.encode(config).write(to: url, options: .atomic)
	}
}
