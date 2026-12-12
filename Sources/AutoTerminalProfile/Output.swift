import Foundation

/// An error with a message for the user
struct AppError: LocalizedError {
	let errorDescription: String?

	init(_ message: String) {
		errorDescription = message
	}
}

/// Prints `message` right away, even when stdout isn't a terminal
func printNow(_ message: String) {
	print(message)
	fflush(nil)
}

func printError(_ error: any Error) {
	FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
}

/// Terminal text colors, disabled when stdout isn't a terminal or `NO_COLOR` is set
enum Style {
	private static let isEnabled =
		isatty(STDOUT_FILENO) == 1 && ProcessInfo.processInfo.environment["NO_COLOR"] == nil

	static func green(_ text: String) -> String {
		color(text, code: 32)
	}

	static func yellow(_ text: String) -> String {
		color(text, code: 33)
	}

	private static func color(_ text: String, code: Int) -> String {
		isEnabled ? "\u{1B}[\(code)m\(text)\u{1B}[39m" : text
	}
}

/// Asks the user to pick one of `options`. Returns `nil` at the end of input.
func select(_ message: String, options: [String], initial: String?) -> String? {
	let defaultIndex = initial.flatMap(options.firstIndex(of:))

	print(message)

	for (index, option) in options.enumerated() {
		print("  \(index + 1). \(option)")
	}

	while true {
		print(defaultIndex.map { "Number [\($0 + 1)]: " } ?? "Number: ", terminator: "")
		fflush(nil)

		guard let input = readLine() else {
			print()
			return nil
		}

		if let option = selection(input, options: options, defaultIndex: defaultIndex) {
			return option
		}
	}
}

/// The option that `input` selects: a number starting at 1, or nothing for the default option
func selection(_ input: String, options: [String], defaultIndex: Int?) -> String? {
	let input = input.trimmingCharacters(in: .whitespaces)

	if input.isEmpty, let defaultIndex {
		return options[defaultIndex]
	}

	guard let number = Int(input), options.indices.contains(number - 1) else {
		return nil
	}

	return options[number - 1]
}
