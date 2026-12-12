import ArgumentParser

extension AutoTerminalProfile {
	struct Config: ParsableCommand {
		static let configuration = CommandConfiguration(
			abstract: "Manage configuration.",
			subcommands: [Show.self, Set.self]
		)
	}
}
