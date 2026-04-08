import ArgumentParser
import Foundation
import MCP

struct ServeCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "serve",
        abstract: "Start MCP server exposing App Intents and Cherri execution as tools"
    )

    @Argument(help: "App name, bundle ID, or path to .app bundle (optional — omit for Cherri-only mode)")
    var app: String?

    @Flag(name: .long, help: "List discovered tools as JSON and exit")
    var list: Bool = false

    func run() async throws {
        var tools: [Tool] = []
        var metadata: AppIntentMetadata?
        var cherriDefinitions: String?

        // Discover App Intent tools if an app is specified
        if let appArg = app {
            let appPath: String
            do {
                appPath = try Discovery.resolveAppPath(appArg)
            } catch {
                FileHandle.standardError.write(Data("Error: \(error)\n".utf8))
                throw ExitCode.failure
            }

            let meta: AppIntentMetadata
            do {
                meta = try Discovery.parse(appPath: appPath)
            } catch {
                FileHandle.standardError.write(Data("Error: \(error)\n".utf8))
                throw ExitCode.failure
            }

            metadata = meta
            tools.append(contentsOf: SchemaGenerator.generateTools(from: meta))

            // Generate Cherri action definitions for discovered intents
            cherriDefinitions = CherriDefinitionGenerator.generate(from: meta)
        }

        // Always add the Cherri tool (with available actions in description if app was discovered)
        tools.append(CherriTool.toolDefinition(availableActions: cherriDefinitions))

        if list {
            let json = try SchemaGenerator.toolsToJSON(tools)
            print(json)
            return
        }

        // Start MCP server on stdio
        let server = Server(
            name: "action-relay",
            version: "0.1.0",
            capabilities: .init(tools: .init())
        )

        let executor = IntentExecutor()
        let capturedMetadata = metadata
        let capturedDefinitions = cherriDefinitions
        let capturedTools = tools

        await server.withMethodHandler(ListTools.self) { _ in
            .init(tools: capturedTools)
        }

        await server.withMethodHandler(CallTool.self) { params in
            // Handle Cherri script execution
            if params.name == "run_cherri_script" {
                return await CherriTool.handle(
                    params: params,
                    executor: executor,
                    definitionsPrefix: capturedDefinitions
                )
            }

            // Handle App Intent tools
            guard let meta = capturedMetadata,
                  let action = meta.actions[params.name]
            else {
                return .init(content: [.text("Unknown tool: \(params.name)")], isError: true)
            }

            let mcpArgs = params.arguments ?? [:]
            var rawArgs: [String: Any] = [:]
            for (key, value) in mcpArgs {
                rawArgs[key] = valueToAny(value)
            }

            let plistParams = WorkflowBuilder.convertArguments(
                rawArgs, action: action, metadata: meta
            )

            let workflowData = WorkflowBuilder.build(
                bundleID: meta.bundleIdentifier,
                appName: meta.appName,
                intentIdentifier: action.identifier,
                parameters: plistParams
            )

            do {
                let result = try await executor.execute(workflowData: workflowData)
                let content = OutputExtractor.toMCPContent(result)
                let isError = OutputExtractor.isError(result)
                return .init(content: content, isError: isError)
            } catch {
                return .init(content: [.text("Execution error: \(error)")], isError: true)
            }
        }

        let transport = StdioTransport()
        try await server.start(transport: transport)
        await server.waitUntilCompleted()
    }
}
