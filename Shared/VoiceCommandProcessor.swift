import Foundation

enum VoiceCommand: String, CaseIterable {
    case newLine = "new line"
    case newParagraph = "new paragraph"
    case period = "period"
    case comma = "comma"
    case questionMark = "question mark"
    case exclamationMark = "exclamation mark"
    case colon = "colon"
    case semicolon = "semicolon"
    case openParenthesis = "open parenthesis"
    case closeParenthesis = "close parenthesis"
    case openQuote = "open quote"
    case closeQuote = "close quote"
    case capitalize = "capitalize"
    case allCaps = "all caps"
    case lowercase = "lowercase"
    case delete = "delete"
    case deleteWord = "delete word"
    case deleteLine = "delete line"
    case undo = "undo"
    
    var replacement: String {
        switch self {
        case .newLine: return "\n"
        case .newParagraph: return "\n\n"
        case .period: return "."
        case .comma: return ","
        case .questionMark: return "?"
        case .exclamationMark: return "!"
        case .colon: return ":"
        case .semicolon: return ";"
        case .openParenthesis: return "("
        case .closeParenthesis: return ")"
        case .openQuote: return "\""
        case .closeQuote: return "\""
        case .capitalize, .allCaps, .lowercase, .delete, .deleteWord, .deleteLine, .undo:
            return "" // These are actions, not replacements
        }
    }
    
    var isAction: Bool {
        switch self {
        case .capitalize, .allCaps, .lowercase, .delete, .deleteWord, .deleteLine, .undo:
            return true
        default:
            return false
        }
    }
}

class VoiceCommandProcessor {
    
    static let shared = VoiceCommandProcessor()
    private init() {}
    
    func processTranscription(_ text: String) -> ProcessedTranscription {
        let lowercaseText = text.lowercased()
        var processedText = text
        var actions: [VoiceCommandAction] = []
        
        // Check for voice commands
        for command in VoiceCommand.allCases {
            let commandPattern = "\\b\(command.rawValue)\\b"
            
            if let regex = try? NSRegularExpression(pattern: commandPattern, options: .caseInsensitive) {
                let matches = regex.matches(in: lowercaseText, options: [], range: NSRange(lowercaseText.startIndex..., in: lowercaseText))
                
                for match in matches.reversed() { // Reverse to maintain indices
                    let range = Range(match.range, in: lowercaseText)!
                    
                    if command.isAction {
                        actions.append(VoiceCommandAction(command: command, range: range))
                        // Remove the command from text
                        processedText.removeSubrange(range)
                    } else {
                        // Replace with actual punctuation/formatting
                        let replacement = command.replacement
                        processedText = processedText.replacingCharacters(in: range, with: replacement)
                    }
                }
            }
        }
        
        return ProcessedTranscription(text: processedText.trimmingCharacters(in: .whitespaces), actions: actions)
    }
    
    func executeActions(_ actions: [VoiceCommandAction], with textProxy: UITextDocumentProxy) {
        for action in actions {
            executeAction(action.command, with: textProxy)
        }
    }
    
    private func executeAction(_ command: VoiceCommand, with textProxy: UITextDocumentProxy) {
        switch command {
        case .capitalize:
            // Capitalize next word (would need more complex implementation)
            break
            
        case .allCaps:
            // Convert last word to uppercase
            if let lastWord = getLastWord(from: textProxy) {
                deleteLastWord(from: textProxy)
                textProxy.insertText(lastWord.uppercased())
            }
            
        case .lowercase:
            // Convert last word to lowercase
            if let lastWord = getLastWord(from: textProxy) {
                deleteLastWord(from: textProxy)
                textProxy.insertText(lastWord.lowercased())
            }
            
        case .delete:
            textProxy.deleteBackward()
            
        case .deleteWord:
            deleteLastWord(from: textProxy)
            
        case .deleteLine:
            // Delete current line (simplified implementation)
            if let beforeCursor = textProxy.documentContextBeforeInput {
                let lines = beforeCursor.components(separatedBy: .newlines)
                if let lastLine = lines.last {
                    for _ in 0..<lastLine.count {
                        textProxy.deleteBackward()
                    }
                }
            }
            
        case .undo:
            // iOS doesn't provide undo in keyboard extensions
            break
            
        default:
            break
        }
    }
    
    private func getLastWord(from textProxy: UITextDocumentProxy) -> String? {
        guard let beforeCursor = textProxy.documentContextBeforeInput else { return nil }
        
        let words = beforeCursor.components(separatedBy: .whitespacesAndNewlines)
        return words.last?.isEmpty == false ? words.last : nil
    }
    
    private func deleteLastWord(from textProxy: UITextDocumentProxy) {
        guard let beforeCursor = textProxy.documentContextBeforeInput else { return }
        
        let words = beforeCursor.components(separatedBy: .whitespacesAndNewlines)
        if let lastWord = words.last, !lastWord.isEmpty {
            for _ in 0..<lastWord.count {
                textProxy.deleteBackward()
            }
            // Delete trailing whitespace
            while let last = textProxy.documentContextBeforeInput?.last,
                  last.isWhitespace {
                textProxy.deleteBackward()
            }
        }
    }
}

// MARK: - Supporting Types
struct ProcessedTranscription {
    let text: String
    let actions: [VoiceCommandAction]
}

struct VoiceCommandAction {
    let command: VoiceCommand
    let range: Range<String.Index>
}

// MARK: - Settings for Voice Commands
class VoiceCommandSettings: ObservableObject {
    static let shared = VoiceCommandSettings()
    
    @Published var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "voice_commands_enabled")
        }
    }
    
    @Published var enabledCommands: Set<VoiceCommand> {
        didSet {
            let commandStrings = enabledCommands.map { $0.rawValue }
            UserDefaults.standard.set(commandStrings, forKey: "enabled_voice_commands")
        }
    }
    
    private init() {
        isEnabled = UserDefaults.standard.bool(forKey: "voice_commands_enabled")
        
        let savedCommands = UserDefaults.standard.stringArray(forKey: "enabled_voice_commands") ?? []
        enabledCommands = Set(savedCommands.compactMap { VoiceCommand(rawValue: $0) })
        
        // Enable all commands by default if none are saved
        if enabledCommands.isEmpty {
            enabledCommands = Set(VoiceCommand.allCases)
        }
    }
}

// MARK: - SwiftUI Settings View
import SwiftUI

struct VoiceCommandSettingsView: View {
    @ObservedObject private var settings = VoiceCommandSettings.shared
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Voice Commands"), 
                       footer: Text("Enable voice commands to control formatting and actions while dictating.")) {
                    Toggle("Enable Voice Commands", isOn: $settings.isEnabled)
                }
                
                if settings.isEnabled {
                    Section("Punctuation Commands") {
                        ForEach(punctuationCommands, id: \.rawValue) { command in
                            VoiceCommandToggle(command: command, settings: settings)
                        }
                    }
                    
                    Section("Formatting Commands") {
                        ForEach(formattingCommands, id: \.rawValue) { command in
                            VoiceCommandToggle(command: command, settings: settings)
                        }
                    }
                    
                    Section("Action Commands") {
                        ForEach(actionCommands, id: \.rawValue) { command in
                            VoiceCommandToggle(command: command, settings: settings)
                        }
                    }
                }
            }
            .navigationTitle("Voice Commands")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var punctuationCommands: [VoiceCommand] {
        [.period, .comma, .questionMark, .exclamationMark, .colon, .semicolon, .openParenthesis, .closeParenthesis, .openQuote, .closeQuote]
    }
    
    private var formattingCommands: [VoiceCommand] {
        [.newLine, .newParagraph, .capitalize, .allCaps, .lowercase]
    }
    
    private var actionCommands: [VoiceCommand] {
        [.delete, .deleteWord, .deleteLine, .undo]
    }
}

struct VoiceCommandToggle: View {
    let command: VoiceCommand
    @ObservedObject var settings: VoiceCommandSettings
    
    var body: some View {
        Toggle(command.rawValue.capitalized, isOn: Binding(
            get: { settings.enabledCommands.contains(command) },
            set: { isEnabled in
                if isEnabled {
                    settings.enabledCommands.insert(command)
                } else {
                    settings.enabledCommands.remove(command)
                }
            }
        ))
    }
}