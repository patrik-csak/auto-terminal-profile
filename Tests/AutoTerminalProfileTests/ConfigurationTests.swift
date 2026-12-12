import Foundation
import Testing

@testable import AutoTerminalProfile

struct ConfigurationTests {
	let directory = TemporaryDirectory()

	var legacyURL: URL { directory.url.appending(path: "legacy/config.json") }

	func load() throws -> Configuration {
		try Configuration.load(from: [directory.configURL, legacyURL]) { "Basic" }
	}

	@Test func `load leaves a partial configuration unchanged`() throws {
		let saved = Configuration(profiles: [.dark: "Clear Dark"])
		try saved.save(to: directory.configURL)

		#expect(try load() == saved)
	}

	@Test func `load prefers the file over the legacy file`() throws {
		try Configuration(profiles: [.dark: "Old"]).save(to: legacyURL)
		let original = try Data(contentsOf: legacyURL)
		var config = try load()
		config.profiles[.dark] = "New"
		try config.save(to: directory.configURL)

		#expect(try load().profiles[.dark] == "New")
		#expect(try Data(contentsOf: legacyURL) == original)
	}

	@Test func `load reads the legacy file when the file doesn't exist`() throws {
		try FileManager.default.createDirectory(
			at: legacyURL.deletingLastPathComponent(),
			withIntermediateDirectories: true
		)
		try Data(#"{"profiles": {"dark": "Clear Dark", "light": "Clear Light"}}"#.utf8)
			.write(to: legacyURL)

		#expect(try load().profiles == [.dark: "Clear Dark", .light: "Clear Light"])
	}

	@Test func `load reports file read errors`() throws {
		try FileManager.default.createDirectory(
			at: directory.configURL, withIntermediateDirectories: true)

		#expect(throws: CocoaError.self) {
			try load()
		}
	}

	@Test func `load reports invalid JSON even with a valid legacy file`() throws {
		try Configuration(profiles: [.dark: "Old"]).save(to: legacyURL)
		try Data("invalid JSON".utf8).write(to: directory.configURL)

		let error = #expect(throws: AppError.self) {
			try load()
		}
		#expect(
			error?.errorDescription == "Invalid configuration file at \(directory.configURL.path)")
	}

	@Test func `load uses the default profile when neither file exists`() throws {
		#expect(try load().profiles == [.dark: "Basic", .light: "Basic"])
		#expect(!FileManager.default.fileExists(atPath: directory.configURL.path))
	}

	@Test func `save writes a file that load reads`() throws {
		let config = Configuration(profiles: [.dark: "Clear Dark", .light: "Clear Light"])

		try config.save(to: directory.configURL)

		#expect(try load() == config)
	}
}
