import AppKit
import Testing

@testable import AutoTerminalProfile

struct AppearanceTests {
	@Test(arguments: [NSAppearance.Name.darkAqua, .accessibilityHighContrastDarkAqua])
	func `dark appearances use the dark profile`(name: NSAppearance.Name) throws {
		let appearance = try #require(NSAppearance(named: name))
		#expect(Appearance(appearance) == .dark)
	}

	@Test(arguments: [NSAppearance.Name.aqua, .accessibilityHighContrastAqua])
	func `light appearances use the light profile`(name: NSAppearance.Name) throws {
		let appearance = try #require(NSAppearance(named: name))
		#expect(Appearance(appearance) == .light)
	}
}
