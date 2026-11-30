import Foundation

/// A minimal line-by-line file reader built on the C `FILE` API.
///
/// Use it instead of `String(contentsOf:)` when you want to process a large file one line
/// at a time without loading it all into memory.
///
/// ```swift
/// let file = QFile(fileURL: url)
/// try file.open()
/// defer { file.close() }
/// while let line = try file.readLine() {
///     print(line)          // includes the trailing "\n"
/// }
/// ```
///
/// You must call ``close()`` before the last reference is released; `deinit` traps if the file
/// is still open.
public class QFile {

    /// Creates a reader for the file at `fileURL`. The file isn't opened until ``open()`` is called.
    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    deinit {
        // You must close before releasing the last reference.
        precondition(self.file == nil)
    }

    private let fileURL: URL
    private var file: UnsafeMutablePointer<FILE>? = nil

    /// Opens the file for reading.
    ///
    /// - Throws: An `NSPOSIXErrorDomain` error (for example `ENOENT` if the file doesn't exist).
    public func open() throws {
        guard let f = fopen(fileURL.path, "r") else {
            throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno), userInfo: nil)
        }
        self.file = f
    }

    /// Closes the file. Safe to call more than once, or on a file that was never opened.
    public func close() {
        if let f = self.file {
            self.file = nil
            let success = fclose(f) == 0
            assert(success)
        }
    }

    /// Reads the next line, including its trailing newline if there is one.
    ///
    /// - Parameter maxLength: The size of the read buffer. A line longer than
    ///   `maxLength - 1` bytes is returned in several pieces.
    /// - Returns: The next line, or `nil` at the end of the file.
    /// - Throws: An `EBADF` `NSPOSIXErrorDomain` error if the file isn't open, or the
    ///   underlying read error.
    public func readLine(maxLength: Int = 1024) throws -> String? {
        guard let f = self.file else {
            throw NSError(domain: NSPOSIXErrorDomain, code: Int(EBADF), userInfo: nil)
        }
        var buffer = [CChar](repeating: 0, count: maxLength)
        guard fgets(&buffer, Int32(maxLength), f) != nil else {
            if feof(f) != 0 {
                return nil
            } else {
                throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno), userInfo: nil)
            }
        }
        return String(cString: buffer)
    }
}
