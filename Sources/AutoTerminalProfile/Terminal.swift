import AppKit

/// Controls the macOS Terminal app
protocol TerminalControlling {
	/// Names of the installed profiles
	func profiles() -> [String]

	/// Name of the default profile for new windows and tabs
	func defaultProfile() -> String?

	/// Uses `profile` for all open tabs and makes it the default
	func setProfile(_ profile: String) throws
}

struct Terminal: TerminalControlling {
	private static let bundleIdentifier = "com.apple.Terminal"

	private let defaults = UserDefaults(suiteName: bundleIdentifier)!

	func profiles() -> [String] {
		(defaults.dictionary(forKey: "Window Settings") ?? [:]).keys
			.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
	}

	func defaultProfile() -> String? {
		defaults.string(forKey: "Default Window Settings")
	}

	func setProfile(_ profile: String) throws {
		guard isRunning else {
			// Terminal reads these when it launches
			defaults.set(profile, forKey: "Default Window Settings")
			defaults.set(profile, forKey: "Startup Window Settings")
			return
		}

		let name = appleScriptString(profile)

		try runAppleScript(
			"""
			tell application "Terminal"
			  set current settings of tabs of windows to settings set \(name)
			  set default settings to settings set \(name)
			end tell
			"""
		)
	}

	private var isRunning: Bool {
		!NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleIdentifier)
			.isEmpty
	}
}

/// `string` as an AppleScript string literal
private func appleScriptString(_ string: String) -> String {
	let escaped =
		string
		.replacingOccurrences(of: "\\", with: "\\\\")
		.replacingOccurrences(of: "\"", with: "\\\"")

	return "\"\(escaped)\""
}

private func runAppleScript(_ source: String) throws {
	var errorInfo: NSDictionary?

	NSAppleScript(source: source)?.executeAndReturnError(&errorInfo)

	guard let errorInfo else {
		return
	}

	var message = errorInfo[NSAppleScript.errorMessage] as? String ?? "AppleScript failed"

	// errAEEventNotPermitted
	if errorInfo[NSAppleScript.errorNumber] as? Int == -1743 {
		message += """
			 Allow auto-terminal-profile, or the app that started it, to control Terminal in System \
			Settings → Privacy & Security → Automation.
			"""
	}

	throw AppError(message)
}
