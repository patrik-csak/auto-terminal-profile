import Foundation
import Testing

@testable import AutoTerminalProfile

struct ConfigFileTests {
	let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
	let file: ConfigFile

	init() {
		file = ConfigFile(
			url: directory.appending(path: "new/config.json"),
			legacyURL: directory.appending(path: "legacy/config.json")
		)
	}

	@Test func `load returns an empty configuration when no file exists`() throws {
		#expect(try file.load() == Config())
	}

	@Test func `save writes a file that load reads`() throws {
		defer { try? FileManager.default.removeItem(at: directory) }
		let config = Config(profiles: [.dark: "Clear Dark", .light: "Clear Light"])

		try file.save(config)

		#expect(try file.load() == config)
	}

	@Test func `load reads the legacy file when the file doesn't exist`() throws {
		defer { try? FileManager.default.removeItem(at: directory) }
		let legacyURL = try #require(file.legacyURL)
		try FileManager.default.createDirectory(
			at: legacyURL.deletingLastPathComponent(),
			withIntermediateDirectories: true
		)
		try Data(#"{"profiles": {"dark": "Clear Dark", "light": "Clear Light"}}"#.utf8)
			.write(to: legacyURL)

		#expect(try file.load() == Config(profiles: [.dark: "Clear Dark", .light: "Clear Light"]))
	}

	@Test func `load prefers the file over the legacy file`() throws {
		defer { try? FileManager.default.removeItem(at: directory) }
		try ConfigFile(url: try #require(file.legacyURL)).save(Config(profiles: [.dark: "Old"]))
		try file.save(Config(profiles: [.dark: "New"]))

		#expect(try file.load().profiles[.dark] == "New")
	}
}
