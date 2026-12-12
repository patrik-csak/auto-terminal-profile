import ArgumentParser
import Foundation
import Noora

extension AutoTerminalProfile.Config {
	struct Set: ParsableCommand {
		static let configuration = CommandConfiguration(
			abstract: "Update configuration.",
			discussion: "Prompts for both profiles when neither option is supplied."
		)

		private static let profileCompletion = CompletionKind.custom { _, _, _ in
			(try? TerminalApp().profiles()) ?? []
		}

		@Option(
			help: .init("Dark mode profile.", valueName: "profile"),
			completion: Self.profileCompletion
		)
		var dark: String?

		@Option(
			help: .init("Light mode profile.", valueName: "profile"),
			completion: Self.profileCompletion
		)
		var light: String?

		var specifiedProfiles: [Appearance: String] {
			[.dark: dark, .light: light].compactMapValues { $0 }
		}

		func run() throws {
			let terminal = try TerminalApp()
			let config = try Configuration.load()
			var profiles = specifiedProfiles

			if profiles.isEmpty {
				profiles = try promptForProfiles(terminal.profiles(), config: config)
			}

			try setProfiles(profiles, in: config, terminal: terminal) {
				Noora().success("Saved configuration")
			}
		}

		static func profileOptions(_ profiles: [String], initialSelection: String?) -> [String] {
			guard let initialSelection, profiles.contains(initialSelection) else {
				return profiles
			}

			// Noora initially selects the first option
			return [initialSelection] + profiles.filter { $0 != initialSelection }
		}

		private func promptForProfiles(
			_ options: [String],
			config: Configuration
		) throws -> [Appearance: String] {
			guard Terminal.isInteractive(), isatty(STDOUT_FILENO) == 1 else {
				throw AppError(
					"Use an interactive terminal or specify --dark, --light, or both."
				)
			}

			guard !options.isEmpty else {
				throw AppError("No Terminal profiles found")
			}

			let noora = Noora()
			var profiles: [Appearance: String] = [:]

			for appearance in Appearance.allCases {
				profiles[appearance] = noora.singleChoicePrompt(
					question: "Select \(appearance) mode profile",
					options: Self.profileOptions(
						options, initialSelection: config.profiles[appearance]
					),
					filterMode: .toggleable,
					autoselectSingleChoice: false
				)
			}

			return profiles
		}
	}
}
