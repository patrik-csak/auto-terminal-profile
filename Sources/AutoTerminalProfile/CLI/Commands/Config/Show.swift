import ArgumentParser
import Foundation
import Noora

extension AutoTerminalProfile.Config {
	struct Show: ParsableCommand {
		static let configuration = CommandConfiguration(
			abstract: "Show configuration."
		)

		func run() throws {
			let config = try Configuration.load()

			let noora = Noora()

			for appearance in Appearance.allCases {
				let symbol = appearance == .dark ? "☾" : "☀"
				let icon = noora.format("\(.accent(symbol))")
				let profile = config.profiles[appearance] ?? "Not configured"

				print("\(icon) \(appearance.rawValue.capitalized) mode profile: \(profile)")
			}
		}
	}
}
