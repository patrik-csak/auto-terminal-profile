import Testing

@testable import AutoTerminalProfile

struct SelectionTests {
	let options = ["Basic", "Clear Dark", "Clear Light"]

	@Test func `number selects the option`() {
		#expect(selection(" 2 ", options: options, defaultIndex: nil) == "Clear Dark")
	}

	@Test func `empty input selects the default option`() {
		#expect(selection("", options: options, defaultIndex: 2) == "Clear Light")
	}

	@Test(arguments: ["", "0", "4", "Basic"])
	func `invalid input selects nothing`(input: String) {
		#expect(selection(input, options: options, defaultIndex: nil) == nil)
	}
}
