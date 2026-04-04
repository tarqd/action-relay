import ArgumentParser
import Foundation

struct RunCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "run",
        abstract: "Compile and execute a Cherri script as an Apple Shortcut"
    )

    @Argument(help: "Path to .cherri source file")
    var script: String

    @Option(name: .long, help: "Execution timeout in seconds")
    var timeout: Int = 30

    @Option(name: .long, help: "Write output to file instead of stdout")
    var output: String?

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

        // Execute via XPC
        let executor = IntentExecutor()
        let result: ExecutionResult
        do {
            result = try await executor.execute(workflowData: workflowData)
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
}
