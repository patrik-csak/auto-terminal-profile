import ArgumentParser
import Foundation

@main
struct AutoTerminalProfile: ParsableCommand {
	static let configuration = CommandConfiguration(
		commandName: "auto-terminal-profile",
		abstract:
			"Automatically switch macOS Terminal profile when system dark / light mode changes.",
		version: "8.3.1",
		subcommands: [ConfigCommand.self, UpdateCommand.self, WatchCommand.self]
	)
}

struct ConfigCommand: ParsableCommand {
	static let configuration = CommandConfiguration(
		commandName: "config",
		abstract: "Manage configuration.",
		subcommands: [ShowCommand.self, SetCommand.self]
	)
}

struct ShowCommand: ParsableCommand {
	static let configuration = CommandConfiguration(
		commandName: "show",
		abstract: "Show configuration."
	)

	func run() throws {
		let switcher = ProfileSwitcher()

		for mode in Mode.allCases {
			let icon = Style.yellow(mode == .dark ? "☾" : "☀")

			let profile = try switcher.profile(for: mode)

			print("\(icon) \(mode.rawValue.capitalized) mode profile: \(profile)")
		}
	}
}

struct SetCommand: ParsableCommand {
	static let configuration = CommandConfiguration(
		commandName: "set",
		abstract: "Update configuration.",
		discussion: "Prompts for both profiles when run without arguments."
	)

	@Argument(help: "Appearance mode.")
	var mode: Mode?

	@Argument(help: "Terminal profile name.")
	var profile: String?

	func validate() throws {
		if mode != nil, profile == nil {
			throw ValidationError("Missing expected argument '<profile>'")
		}
	}

	func run() throws {
		let switcher = ProfileSwitcher()
		let profiles: [Mode: String]

		if let mode, let profile {
			profiles = [mode: profile]
		} else if let selectedProfiles = try promptForProfiles(switcher) {
			profiles = selectedProfiles
		} else {
			return
		}

		try switcher.save(profiles)
		print("\(Style.green("✔")) Saved configuration")
		try switcher.update(ifCurrentModeIn: profiles.keys)
	}

	private func promptForProfiles(_ switcher: ProfileSwitcher) throws -> [Mode: String]? {
		let options = switcher.terminal.profiles()

		guard !options.isEmpty else {
			throw AppError("Terminal has no profiles")
		}

		var profiles: [Mode: String] = [:]

		for mode in Mode.allCases {
			let profile = select(
				"Select \(mode) mode profile",
				options: options,
				initial: try? switcher.profile(for: mode)
			)

			guard let profile else {
				return nil
			}

			profiles[mode] = profile
		}

		return profiles
	}
}

struct UpdateCommand: ParsableCommand {
	static let configuration = CommandConfiguration(
		commandName: "update",
		abstract: "Update Terminal profile based on the mode."
	)

	@Argument(help: "Appearance mode. Defaults to current system appearance mode.")
	var mode: Mode?

	func run() throws {
		try ProfileSwitcher().update(mode: mode)
	}
}

struct WatchCommand: ParsableCommand {
	static let configuration = CommandConfiguration(
		commandName: "watch",
		abstract: "Watch for appearance mode changes and update the Terminal profile."
	)

	func run() throws {
		MainActor.assumeIsolated {
			let watcher = Watcher(switcher: ProfileSwitcher())

			watcher.sync()
			Appearance.observeChanges {
				printNow("Appearance changed")
				watcher.sync()
			}
			printNow("Watching for appearance changes")
		}

		RunLoop.main.run()
	}
}
