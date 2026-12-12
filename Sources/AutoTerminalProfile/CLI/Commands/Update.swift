import ArgumentParser

extension AutoTerminalProfile {
	struct Update: ParsableCommand {
		static let configuration = CommandConfiguration(
			abstract: "Apply the Terminal profile for the specified appearance."
		)

		@Argument(help: "Defaults to the current system appearance.")
		var appearance: Appearance?

		func run() throws {
			try updateProfile(for: appearance ?? Appearance.current(), terminal: TerminalApp())
		}
	}
}
