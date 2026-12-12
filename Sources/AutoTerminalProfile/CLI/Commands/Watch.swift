import ArgumentParser
import Foundation

extension AutoTerminalProfile {
	struct Watch: ParsableCommand {
		static let configuration = CommandConfiguration(
			abstract: "Watch for appearance changes and update the Terminal profile."
		)

		func run() throws {
			try MainActor.assumeIsolated {
				let watcher = ProfileWatcher(terminal: try TerminalApp()) { error in
					let message = "\(Date.now.ISO8601Format()) \(Watch.fullMessage(for: error))\n"
					try? FileHandle.standardError.write(contentsOf: Data(message.utf8))
				}
				watcher.run()
			}
		}
	}
}
