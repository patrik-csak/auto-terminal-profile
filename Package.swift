// swift-tools-version: 6.2

import PackageDescription

let package = Package(
	name: "auto-terminal-profile",
	platforms: [.macOS(.v15)],
	products: [
		.executable(name: "auto-terminal-profile", targets: ["AutoTerminalProfile"])
	],
	dependencies: [
		.package(url: "https://github.com/apple/swift-argument-parser", from: "1.8.0"),
		.package(url: "https://github.com/tuist/Noora", .upToNextMinor(from: "0.57.9")),
	],
	targets: [
		.executableTarget(
			name: "AutoTerminalProfile",
			dependencies: [
				.product(name: "ArgumentParser", package: "swift-argument-parser"),
				.product(name: "Noora", package: "Noora"),
			]
		),
		.testTarget(
			name: "AutoTerminalProfileTests", dependencies: ["AutoTerminalProfile"]),
	]
)
