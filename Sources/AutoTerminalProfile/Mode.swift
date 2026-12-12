import ArgumentParser

/// System appearance mode
enum Mode: String, CaseIterable, Codable, CodingKeyRepresentable, ExpressibleByArgument {
	case dark
	case light

	/// The mode for a value of the `AppleInterfaceStyle` user default, which is `Dark` in dark mode
	/// and absent in light mode
	init(interfaceStyle: String?) {
		self = interfaceStyle == "Dark" ? .dark : .light
	}
}
