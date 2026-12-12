import AppKit
import OSAKit

protocol TerminalController {
	func defaultProfile() -> String?
	func profiles() -> [String]
	func setProfile(_ profile: String) throws
}

extension TerminalController {
	func validateProfile(_ profile: String) throws {
		let installedProfiles = profiles()

		guard installedProfiles.contains(profile) else {
			throw AppError(
				"Terminal has no profile named “\(profile)”. Available profiles: "
					+ installedProfiles.joined(separator: ", ")
			)
		}
	}
}

struct TerminalApp: TerminalController {
	private static let bundleIdentifier = "com.apple.Terminal"

	private let defaults: UserDefaults

	init() throws {
		guard let defaults = UserDefaults(suiteName: Self.bundleIdentifier) else {
			throw AppError("Could not access Terminal settings")
		}

		self.defaults = defaults
	}

	func defaultProfile() -> String? {
		defaults.string(forKey: "Default Window Settings")
	}

	func profiles() -> [String] {
		(defaults.dictionary(forKey: "Window Settings") ?? [:]).keys
			.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
	}

	func setProfile(_ profile: String) throws {
		guard isRunning else {
			defaults.set(profile, forKey: "Default Window Settings")
			defaults.set(profile, forKey: "Startup Window Settings")
			return
		}

		let script = OSAScript(
			source: """
				on applyProfile(profileName)
					tell application "Terminal"
						set current settings of tabs of windows to settings set profileName
						set default settings to settings set profileName
						set startup settings to settings set profileName
					end tell
				end applyProfile
				""",
			language: OSALanguage(forName: "AppleScript")
		)

		var errorInfo: NSDictionary?
		script.executeHandler(withName: "applyProfile", arguments: [profile], error: &errorInfo)

		if let errorInfo {
			let message = errorInfo[OSAScriptErrorMessageKey] as? String
			throw AppError(message ?? "Could not switch Terminal profiles")
		}
	}

	private var isRunning: Bool {
		!NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleIdentifier)
			.isEmpty
	}
}
