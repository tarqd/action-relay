import ArgumentParser
import Foundation

struct RunCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "run",
        abstract: "Compile and execute a Cherri script as an Apple Shortcut",
        discussion: """
            Pass input to the script via --input (text), --input-file (single file), \
            or --input-file repeated (multiple files). Inside the Cherri script, access \
            the input via the ShortcutInput global, e.g.: @input = ShortcutInput
            """
    )

    @Argument(help: "Path to .cherri source file")
    var script: String

    @Option(name: .long, help: "Execution timeout in seconds")
    var timeout: Int = 30

    @Option(name: .long, help: "Write output to file instead of stdout")
    var output: String?

    @Option(name: .long, help: "Pass text input to the workflow (accessible as ShortcutInput)")
    var input: String?

    @Option(name: .long, parsing: .singleValue, help: "Pass file input(s) to the workflow (repeatable for multiple files)")
    var inputFile: [String] = []

    @Flag(name: .long, help: "Read text input from stdin")
    var inputStdin: Bool = false

    @Flag(name: .long, help: "Compile only — write .shortcut file without executing")
    var compileOnly: Bool = false

    func run() async throws {
        let scriptPath = (script as NSString).standardizingPath
        guard FileManager.default.fileExists(atPath: scriptPath) else {
            FileHandle.standardError.write(Data("Error: File not found: \(scriptPath)\n".utf8))
            throw ExitCode.failure
        }

        // Compile
        let workflowData: Data
        do {
            workflowData = try CherriCompiler.compile(sourceFile: scriptPath)
        } catch {
            FileHandle.standardError.write(Data("Error: \(error)\n".utf8))
            throw ExitCode.failure
        }

        if compileOnly {
            let outputPath = output ?? (scriptPath as NSString).deletingPathExtension + ".shortcut"
            try workflowData.write(to: URL(fileURLWithPath: outputPath))
            print("Compiled: \(outputPath) (\(workflowData.count) bytes)")
            return
        }

        // Build workflow input
        let workflowInput = try resolveInput()

        // Execute via XPC
        let executor = IntentExecutor()
        let result: ExecutionResult
        do {
            result = try await executor.execute(workflowData: workflowData, input: workflowInput)
        } catch {
            FileHandle.standardError.write(Data("Execution error: \(error)\n".utf8))
            throw ExitCode.failure
        }

        // Output results
        if let error = result.error {
            FileHandle.standardError.write(Data("Shortcut error: \(error)\n".utf8))
            throw ExitCode.failure
        }

        let text = result.values.joined(separator: "\n")
        if let outputPath = output {
            try text.write(toFile: outputPath, atomically: true, encoding: .utf8)
        } else {
            if !text.isEmpty {
                print(text)
            }
        }
    }

    /// Resolve --input, --input-file, and --input-stdin into a single workflow input value.
    /// Returns nil if no input flags were specified.
    /// - Text input → NSString
    /// - Single file → NSURL
    /// - Multiple files → NSArray of NSURLs
    /// - Mixed text + files → NSArray
    private func resolveInput() throws -> AnyObject? {
        var items: [AnyObject] = []

        // Text input from --input
        if let textInput = input {
            items.append(textInput as NSString)
        }

        // Text input from stdin
        if inputStdin {
            let stdinData = FileHandle.standardInput.readDataToEndOfFile()
            if let str = String(data: stdinData, encoding: .utf8) {
                items.append(str as NSString)
            }
        }

        // File inputs from --input-file (repeatable)
        for filePath in inputFile {
            let expandedPath = (filePath as NSString).standardizingPath
            guard FileManager.default.fileExists(atPath: expandedPath) else {
                FileHandle.standardError.write(
                    Data("Error: Input file not found: \(expandedPath)\n".utf8))
                throw ExitCode.failure
            }
            let url = URL(fileURLWithPath: expandedPath)
            items.append(url as NSURL)
        }

        if items.isEmpty {
            return nil
        }
        if items.count == 1 {
            return items[0]
        }
        return items as NSArray
    }
}
