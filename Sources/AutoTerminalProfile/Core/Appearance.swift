import AppKit

enum Appearance: String, CaseIterable, Codable, CodingKeyRepresentable {
	case dark
	case light

	init(_ appearance: NSAppearance) {
		self = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? .dark : .light
	}

	static func current() -> Appearance {
		MainActor.assumeIsolated {
			Appearance(NSApplication.shared.effectiveAppearance)
		}
	}

	@MainActor
	static func observeChanges(handler: @escaping @MainActor () -> Void) -> NSKeyValueObservation {
		NSApplication.shared.observe(\.effectiveAppearance) { _, _ in
			Task { @MainActor in handler() }
		}
	}
}
