import Testing

@testable import AutoTerminalProfile

struct SelectionTests {
	let options = ["Basic", "Clear Dark", "Clear Light"]

	@Test func `an unavailable profile leaves the options unchanged`() {
		#expect(
			AutoTerminalProfile.Config.Set.profileOptions(options, initialSelection: "Removed")
				== options)
	}

	@Test func `no initial selection leaves the options unchanged`() {
		#expect(
			AutoTerminalProfile.Config.Set.profileOptions(options, initialSelection: nil) == options
		)
	}

	@Test func `the initial selection comes first and the others keep their order`() {
		let ordered = AutoTerminalProfile.Config.Set.profileOptions(
			options, initialSelection: "Clear Light")

		#expect(ordered == ["Clear Light", "Basic", "Clear Dark"])
	}
}
