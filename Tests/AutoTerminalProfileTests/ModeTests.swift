import Testing

@testable import AutoTerminalProfile

struct ModeTests {
	@Test func `interface style Dark is dark mode`() {
		#expect(Mode(interfaceStyle: "Dark") == .dark)
	}

	@Test func `missing interface style is light mode`() {
		#expect(Mode(interfaceStyle: nil) == .light)
	}
}
