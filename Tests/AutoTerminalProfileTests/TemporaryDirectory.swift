import Foundation

final class TemporaryDirectory {
	let url = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)

	var configURL: URL { url.appending(path: "config.json") }

	deinit {
		try? FileManager.default.removeItem(at: url)
	}
}
