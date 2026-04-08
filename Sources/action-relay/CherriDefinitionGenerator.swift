import Foundation

enum CherriDefinitionGenerator {

    /// Generate Cherri action definitions from discovered App Intent metadata.
    /// Returns a .cherri source string that can be #include'd or prepended to scripts.
    static func generate(from metadata: AppIntentMetadata) -> String {
        var lines: [String] = []
        lines.append("// Auto-generated Cherri action definitions for \(metadata.appName)")
        lines.append("// Bundle: \(metadata.bundleIdentifier)")
        lines.append("")

        let actions = metadata.actions.values
            .filter { $0.isDiscoverable }
            .sorted { $0.identifier < $1.identifier }

        for action in actions {
            let def = generateDefinition(
                action: action,
                bundleID: metadata.bundleIdentifier,
                enums: metadata.enums
            )
            lines.append(def)
            lines.append("")
        }

        return lines.joined(separator: "\n")
    }

    /// Generate a single action definition string.
    private static func generateDefinition(
        action: ActionMetadata,
        bundleID: String,
        enums: [String: EnumMetadata]
    ) -> String {
        let identifier = "\(bundleID).\(action.identifier)"
        let name = sanitizeName(action.identifier)

        // Build argument list and collect parameter hints to emit as header comments
        // (inline comments inside Cherri action definitions break the parser).
        var args: [String] = []
        var hints: [String] = []
        for param in action.parameters {
            args.append(argumentString(for: param))
            if let hint = parameterHint(for: param, enums: enums) {
                hints.append("//   - \(param.name): \(hint)")
            }
        }

        // Output type
        let outputSuffix: String
        if let outputType = action.outputType {
            let cherriType = cherriTypeName(for: outputType)
            outputSuffix = ": \(cherriType)"
        } else {
            outputSuffix = ""
        }

        // Header comments: description + parameter hints
        var header: [String] = []
        if let desc = action.descriptionText {
            header.append("// \(desc)")
        }
        header.append(contentsOf: hints)

        // Format: single line for 0-1 args, multi-line for 2+
        let body: String
        if args.isEmpty {
            body = "action '\(identifier)' \(name)()\(outputSuffix)"
        } else if args.count == 1 {
            body = "action '\(identifier)' \(name)(\(args[0]))\(outputSuffix)"
        } else {
            var lines: [String] = []
            lines.append("action '\(identifier)' \(name)(")
            for (i, arg) in args.enumerated() {
                let comma = i < args.count - 1 ? "," : ""
                lines.append("    \(arg)\(comma)")
            }
            lines.append(")\(outputSuffix)")
            body = lines.joined(separator: "\n")
        }

        return (header + [body]).joined(separator: "\n")
    }

    /// Generate a single argument string like: text ?title: 'title' = "default"
    private static func argumentString(for param: ParameterMetadata) -> String {
        let cherriType = cherriTypeName(for: param.valueType)
        let optional = param.isOptional ? "?" : ""
        let paramName = sanitizeName(param.name)
        let key = param.name  // The WFWorkflowActionParameters key

        var result = "\(cherriType) \(optional)\(paramName): '\(key)'"

        // Add default value if present
        if let defaultVal = param.defaultValue {
            switch defaultVal {
            case .string(let s):
                result += " = \"\(escapeString(s))\""
            case .bool(let b):
                result += " = \(b)"
            case .integer(let i):
                result += " = \(i)"
            case .double(let d):
                result += " = \(d)"
            }
        }

        return result
    }

    /// Hint string describing non-obvious parameter types (enum cases, entity types, etc.).
    /// Cherri doesn't allow inline comments inside action definitions, so these are
    /// emitted as header comments above the action.
    private static func parameterHint(
        for param: ParameterMetadata,
        enums: [String: EnumMetadata]
    ) -> String? {
        switch param.valueType {
        case .linkEnumeration(let identifier):
            if let enumMeta = enums[identifier], !enumMeta.cases.isEmpty {
                let values = enumMeta.cases.map { $0.identifier }.joined(separator: ", ")
                return "one of: \(values)"
            }
            return nil
        case .intentFile:
            return "file, image, or media variable"
        case .entity(let typeName):
            return "entity ID for \(typeName)"
        default:
            return nil
        }
    }

    /// Map our ValueType to the closest Cherri type name.
    private static func cherriTypeName(for valueType: ValueType) -> String {
        switch valueType {
        case .primitive(.string): return "text"
        case .primitive(.bool): return "bool"
        case .primitive(.integer): return "number"
        case .primitive(.double): return "float"
        case .primitive(.date): return "text"
        case .primitive(.url): return "text"
        case .primitive(.location): return "dictionary"
        case .linkEnumeration: return "text"
        case .entity: return "variable"
        case .intentFile: return "variable"
        case .array: return "array"
        case .measurement: return "float"
        case .unknown: return "variable"
        }
    }

    /// Sanitize an identifier to be a valid Cherri function/variable name.
    /// Converts e.g. "CreateNoteIntent" → "createNote", removes "Intent" suffix.
    private static func sanitizeName(_ name: String) -> String {
        var s = name

        // Remove "Intent" suffix if present
        if s.hasSuffix("Intent") {
            s = String(s.dropLast(6))
        }

        // Lowercase first character
        if let first = s.first {
            s = first.lowercased() + s.dropFirst()
        }

        // Replace non-alphanumeric chars with underscore
        s = String(s.map { $0.isLetter || $0.isNumber || $0 == "_" ? $0 : Character("_") })

        // Ensure it starts with a letter
        if let first = s.first, !first.isLetter {
            s = "action_" + s
        }

        return s.isEmpty ? "unnamed" : s
    }

    /// Escape special characters in a string for Cherri source.
    private static func escapeString(_ s: String) -> String {
        s.replacingOccurrences(of: "\\", with: "\\\\")
         .replacingOccurrences(of: "\"", with: "\\\"")
         .replacingOccurrences(of: "\n", with: "\\n")
    }

    /// Write generated definitions to a file, returning the path.
    static func writeDefinitions(
        from metadata: AppIntentMetadata,
        to directory: String? = nil
    ) throws -> String {
        let source = generate(from: metadata)
        let dir = directory ?? FileManager.default.temporaryDirectory.path
        let filename = sanitizeName(metadata.appName) + "-actions.cherri"
        let path = (dir as NSString).appendingPathComponent(filename)
        try source.write(toFile: path, atomically: true, encoding: .utf8)
        return path
    }
}
