import Foundation
import MCP

enum CherriTool {

    static func toolDefinition() -> Tool {
        Tool(
            name: "run_cherri_script",
            description: """
                Compile and execute a Cherri script as an Apple Shortcut workflow. \
                Cherri is a programming language that compiles to .shortcut binary plist format. \
                Use this for multi-step workflows, control flow, menus, and composing multiple shortcut actions. \
                See https://cherrilang.org/language/ for syntax reference.
                """,
            inputSchema: .object([
                "type": "object",
                "properties": .object([
                    "source": .object([
                        "type": "string",
                        "description": "Complete Cherri source code to compile and run",
                    ]),
                ]),
                "required": .array(["source"]),
            ])
        )
    }

    static func handle(
        params: CallTool.Params,
        executor: IntentExecutor
    ) async -> CallTool.Result {
        // Extract source
        guard let sourceValue = params.arguments?["source"],
              let source = sourceValue.stringValue,
              !source.isEmpty
        else {
            return .init(
                content: [.text("Missing or empty 'source' parameter")],
                isError: true
            )
        }

        // Compile
        let workflowData: Data
        do {
            workflowData = try CherriCompiler.compile(source: source)
        } catch {
            return .init(
                content: [.text("Compilation error: \(error)")],
                isError: true
            )
        }

        // Execute
        do {
            let result = try await executor.execute(workflowData: workflowData)
            let content = OutputExtractor.toMCPContent(result)
            let isError = OutputExtractor.isError(result)
            return .init(content: content, isError: isError)
        } catch {
            return .init(
                content: [.text("Execution error: \(error)")],
                isError: true
            )
        }
    }
}
