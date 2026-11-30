import Foundation
import InputReader
import Testing

struct QFileTests {

    /// Writes `contents` to a unique temporary file and returns its URL.
    private func makeTemporaryFile(_ contents: String) throws -> URL {
        let url = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try contents.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    @Test func readLine_returnsEachLineThenNil() throws {
        let url = try makeTemporaryFile("one\ntwo\nthree")
        defer { try? FileManager.default.removeItem(at: url) }

        let file = QFile(fileURL: url)
        try file.open()
        defer { file.close() }

        #expect(try file.readLine() == "one\n")
        #expect(try file.readLine() == "two\n")
        #expect(try file.readLine() == "three")
        #expect(try file.readLine() == nil)
    }

    @Test func readLine_longLineIsReturnedInPieces() throws {
        let url = try makeTemporaryFile("abcdef\n")
        defer { try? FileManager.default.removeItem(at: url) }

        let file = QFile(fileURL: url)
        try file.open()
        defer { file.close() }

        // A buffer of 4 holds 3 characters plus the terminating NUL.
        #expect(try file.readLine(maxLength: 4) == "abc")
        #expect(try file.readLine(maxLength: 4) == "def")
        #expect(try file.readLine(maxLength: 4) == "\n")
    }

    @Test func readLine_throwsWhenNotOpen() {
        let file = QFile(fileURL: URL.temporaryDirectory.appending(path: "unused"))
        #expect(throws: (any Error).self) {
            try file.readLine()
        }
    }

    @Test func open_throwsForMissingFile() {
        let file = QFile(fileURL: URL.temporaryDirectory.appending(path: UUID().uuidString))
        #expect(throws: (any Error).self) {
            try file.open()
        }
    }

    @Test func close_canBeCalledRepeatedly() throws {
        let url = try makeTemporaryFile("x")
        defer { try? FileManager.default.removeItem(at: url) }

        let file = QFile(fileURL: url)
        try file.open()
        file.close()
        file.close()
    }
}
