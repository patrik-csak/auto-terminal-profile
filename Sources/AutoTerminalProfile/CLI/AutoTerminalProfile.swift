import ArgumentParser

@main
struct AutoTerminalProfile: ParsableCommand {
	static let configuration = CommandConfiguration(
		commandName: "auto-terminal-profile",
		abstract:
			"Automatically switch Terminal profiles when the macOS appearance changes.",
		version: "9.0.0-dev",
		subcommands: [Config.self, Update.self, Watch.self]
	)
}

extension Appearance: ExpressibleByArgument {}
