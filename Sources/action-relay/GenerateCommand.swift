import ArgumentParser
import Foundation

struct GenerateCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "generate",
        abstract: "Generate Cherri action definitions from an app's App Intents"
    )

    @Argument(help: "App name, bundle ID, or path to .app bundle")
    var app: String

    @Option(name: .shortAndLong, help: "Output file path (default: <app>-actions.cherri in current directory)")
    var output: String?

    func run() async throws {
        let appPath: String
        do {
            appPath = try Discovery.resolveAppPath(app)
        } catch {
            FileHandle.standardError.write(Data("Error: \(error)\n".utf8))
            throw ExitCode.failure
        }

        let metadata: AppIntentMetadata
        do {
            metadata = try Discovery.parse(appPath: appPath)
        } catch {
            FileHandle.standardError.write(Data("Error: \(error)\n".utf8))
            throw ExitCode.failure
        }

        let source = CherriDefinitionGenerator.generate(from: metadata)
        let actionCount = metadata.actions.values.filter { $0.isDiscoverable }.count

        if let outputPath = output {
            try source.write(toFile: outputPath, atomically: true, encoding: .utf8)
            print("Generated \(actionCount) action definitions → \(outputPath)")
        } else {
            // Print to stdout for piping
            print(source, terminator: "")
        }
    }
}
