import Foundation

struct Configuration: Codable, Equatable {
	var profiles: [Appearance: String] = [:]

	func profile(for appearance: Appearance) throws -> String {
		guard let profile = profiles[appearance] else {
			throw AppError("No profile configured for \(appearance) mode")
		}

		return profile
	}
}

extension Configuration {
	static let fileURL = URL.applicationSupportDirectory.appending(
		path: "auto-terminal-profile/config.json"
	)
	static let searchPaths = [
		fileURL,
		URL.homeDirectory.appending(
			path: "Library/Preferences/auto-terminal-profile-nodejs/config.json"
		),
	]

	static func load(
		from urls: [URL] = searchPaths,
		defaultProfile: () throws -> String? = { try TerminalApp().defaultProfile() }
	) throws -> Configuration {
		for url in urls {
			do {
				let data = try Data(contentsOf: url)
				return try JSONDecoder().decode(Configuration.self, from: data)
			} catch CocoaError.fileReadNoSuchFile {
				continue
			} catch is DecodingError {
				throw AppError("Invalid configuration file at \(url.path)")
			}
		}

		guard let profile = try defaultProfile() else {
			return Configuration()
		}

		return Configuration(profiles: [.dark: profile, .light: profile])
	}

	func save(to url: URL = fileURL) throws {
		try FileManager.default.createDirectory(
			at: url.deletingLastPathComponent(),
			withIntermediateDirectories: true
		)

		try JSONEncoder().encode(self).write(to: url, options: .atomic)
	}
}
