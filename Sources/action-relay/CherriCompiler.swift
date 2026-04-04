import Foundation

enum CherriCompiler {

    enum CompilationError: Error, CustomStringConvertible {
        case compilerNotFound
        case compilationFailed(stderr: String, exitCode: Int32)
        case outputNotFound(path: String)

        var description: String {
            switch self {
            case .compilerNotFound:
                return "Cherri compiler not found. Install with: brew tap electrikmilk/cherri && brew install electrikmilk/cherri/cherri"
            case .compilationFailed(let stderr, let exitCode):
                return "Cherri compilation failed (exit \(exitCode)):\n\(stderr)"
            case .outputNotFound(let path):
                return "Compiled .shortcut file not found at \(path)"
            }
        }
    }

    /// Compile a .cherri source file and return the resulting .shortcut binary plist data.
    static func compile(sourceFile: String) throws -> Data {
        guard let compiler = findCompiler() else {
            throw CompilationError.compilerNotFound
        }

        let sourceURL = URL(fileURLWithPath: sourceFile)
        let shortcutPath = sourceURL.deletingPathExtension().appendingPathExtension("shortcut").path

        let process = Process()
        process.executableURL = URL(fileURLWithPath: compiler)
        process.arguments = [sourceFile]
        // Run cherri in the source file's directory so output lands there
        process.currentDirectoryURL = sourceURL.deletingLastPathComponent()

        let stderrPipe = Pipe()
        process.standardError = stderrPipe
        // Suppress stdout from compiler
        process.standardOutput = FileHandle.nullDevice

        try process.run()
        process.waitUntilExit()

        let stderrData = stderrPipe.fileHandleForReading.readDataToEndOfFile()
        let stderrString = String(data: stderrData, encoding: .utf8) ?? ""

        guard process.terminationStatus == 0 else {
            throw CompilationError.compilationFailed(
                stderr: stderrString, exitCode: process.terminationStatus)
        }

        guard FileManager.default.fileExists(atPath: shortcutPath) else {
            throw CompilationError.outputNotFound(path: shortcutPath)
        }

        guard let data = FileManager.default.contents(atPath: shortcutPath) else {
            throw CompilationError.outputNotFound(path: shortcutPath)
        }

        return data
    }

    /// Compile Cherri source code from a string. Writes to a temp file, compiles, and cleans up.
    static func compile(source: String) throws -> Data {
        let tempDir = FileManager.default.temporaryDirectory
        let uuid = UUID().uuidString
        let cherriPath = tempDir.appendingPathComponent("\(uuid).cherri").path
        let shortcutPath = tempDir.appendingPathComponent("\(uuid).shortcut").path

        // Write source to temp file
        try source.write(toFile: cherriPath, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(atPath: cherriPath)
            try? FileManager.default.removeItem(atPath: shortcutPath)
        }

        return try compile(sourceFile: cherriPath)
    }

    /// Search for the cherri compiler binary.
    static func findCompiler() -> String? {
        // Check PATH via which
        let which = Process()
        which.executableURL = URL(fileURLWithPath: "/usr/bin/which")
        which.arguments = ["cherri"]
        let pipe = Pipe()
        which.standardOutput = pipe
        which.standardError = FileHandle.nullDevice
        do {
            try which.run()
            which.waitUntilExit()
            if which.terminationStatus == 0 {
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let path = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
                if let path, !path.isEmpty {
                    return path
                }
            }
        } catch {}

        // Check common locations
        let candidates = [
            "/opt/homebrew/bin/cherri",
            "/usr/local/bin/cherri",
            "\(NSHomeDirectory())/.local/bin/cherri",
        ]
        for path in candidates {
            if FileManager.default.isExecutableFile(atPath: path) {
                return path
            }
        }

        return nil
    }
}
