import Testing

@testable import AutoTerminalProfile

struct SetCommandTests {
	@Test func `no options leaves both profiles unspecified for the picker`() throws {
		let command = try AutoTerminalProfile.Config.Set.parse([])

		#expect(command.specifiedProfiles.isEmpty)
	}

	@Test(arguments: Appearance.allCases)
	func `one option specifies only that appearance`(appearance: Appearance) throws {
		let command = try AutoTerminalProfile.Config.Set.parse(["--\(appearance.rawValue)=Basic"])

		#expect(command.specifiedProfiles == [appearance: "Basic"])
	}

	@Test(arguments: [
		["--dark", "Clear Dark", "--light", "Clear Light"],
		["--light=Clear Light", "--dark=Clear Dark"],
	])
	func `both options work in either order`(arguments: [String]) throws {
		let command = try AutoTerminalProfile.Config.Set.parse(arguments)

		#expect(command.specifiedProfiles == [.dark: "Clear Dark", .light: "Clear Light"])
	}
}
