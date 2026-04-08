import ArgumentParser
import Foundation
import MCP

@main
struct ActionRelay: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "action-relay",
        abstract: "MCP server and CLI for App Intents and Cherri scripts",
        version: "0.1.0",
        subcommands: [ServeCommand.self, RunCommand.self, GenerateCommand.self],
        defaultSubcommand: ServeCommand.self
    )
}

/// Convert MCP Value to Any for plist serialization.
func valueToAny(_ value: MCP.Value) -> Any {
    if let s = value.stringValue { return s }
    if let i = value.intValue { return i }
    if let d = value.doubleValue { return d }
    if let b = value.boolValue { return b }
    if let arr = value.arrayValue { return arr.map { valueToAny($0) } }
    if let obj = value.objectValue {
        var result: [String: Any] = [:]
        for (k, v) in obj {
            result[k] = valueToAny(v)
        }
        return result
    }
    return "\(value)"
}
