import Foundation
import MCP

enum CherriTool {

    static func toolDefinition(availableActions: String? = nil) -> Tool {
        var description = """
            Compile and execute a Cherri script as an Apple Shortcut workflow. \
            Cherri is a programming language that compiles to .shortcut binary plist format. \
            Use this for multi-step workflows, control flow, menus, and composing multiple shortcut actions. \
            See https://cherrilang.org/language/ for syntax reference.
            """

        if let actions = availableActions {
            description += "\n\nThe following app-specific actions are pre-defined and available:\n\(actions)"
        }

        return Tool(
            name: "run_cherri_script",
            description: description,
            inputSchema: .object([
                "type": "object",
                "properties": .object([
                    "source": .object([
                        "type": "string",
                        "description": "Complete Cherri source code to compile and run. App-specific action definitions are auto-included — do not redefine them.",
                    ]),
                    "input": .object([
                        "type": "string",
                        "description": "Optional text input passed as ShortcutInput to the workflow",
                    ]),
                    "input_files": .object([
                        "type": "array",
                        "items": .object(["type": "string"]),
                        "description": "Optional file paths passed as ShortcutInput to the workflow",
                    ]),
                ]),
                "required": .array(["source"]),
            ])
        )
    }

    static func handle(
        params: CallTool.Parameters,
        executor: IntentExecutor,
        definitionsPrefix: String? = nil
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

        // Prepend auto-generated action definitions if available
        let fullSource: String
        if let prefix = definitionsPrefix {
            fullSource = prefix + "\n" + source
        } else {
            fullSource = source
        }

        // Compile
        let workflowData: Data
        do {
            workflowData = try CherriCompiler.compile(source: fullSource)
        } catch {
            return .init(
                content: [.text("Compilation error: \(error)")],
                isError: true
            )
        }

        // Build workflow input from MCP params
        let workflowInput = buildInput(from: params.arguments)

        // Execute
        do {
            let result = try await executor.execute(workflowData: workflowData, input: workflowInput)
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

    /// Build a workflow input value from MCP tool arguments.
    private static func buildInput(from arguments: [String: Value]?) -> AnyObject? {
        var items: [AnyObject] = []

        if let textValue = arguments?["input"], let text = textValue.stringValue {
            items.append(text as NSString)
        }

        if let filesValue = arguments?["input_files"], let files = filesValue.arrayValue {
            for fileValue in files {
                if let path = fileValue.stringValue {
                    let expanded = (path as NSString).standardizingPath
                    items.append(URL(fileURLWithPath: expanded) as NSURL)
                }
            }
        }

        if items.isEmpty { return nil }
        if items.count == 1 { return items[0] }
        return items as NSArray
    }
}
