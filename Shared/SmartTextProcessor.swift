import UIKit
import Foundation

class SmartTextProcessor {
    
    static let shared = SmartTextProcessor()
    private init() {}
    
    private let commonCorrections: [String: String] = [
        // Common voice recognition errors
        "to": "too",
        "there": "their",
        "your": "you're",
        "its": "it's",
        "then": "than",
        "weather": "whether",
        "accept": "except",
        "effect": "affect",
        "loose": "lose",
        "break": "brake",
        "complement": "compliment",
        "principal": "principle",
        "stationary": "stationery",
        "desert": "dessert",
        "capital": "capitol",
        "council": "counsel"
    ]
    
    private let contextualSuggestions: [String: [String]] = [
        "email": ["address", "message", "send", "reply", "forward", "attachment", "subject"],
        "meeting": ["schedule", "agenda", "attendees", "conference", "room", "zoom", "call"],
        "project": ["deadline", "milestone", "task", "progress", "team", "status", "update"],
        "phone": ["number", "call", "contact", "message", "text", "voicemail", "dial"],
        "address": ["street", "city", "state", "zip", "country", "home", "work"],
        "time": ["clock", "schedule", "appointment", "calendar", "date", "hour", "minute"],
        "money": ["dollar", "cost", "price", "budget", "expense", "payment", "invoice"],
        "food": ["restaurant", "order", "delivery", "recipe", "ingredients", "cook", "eat"]
    ]
    
    func processText(_ text: String, context: TextContext) -> ProcessedText {
        var processedText = text
        var suggestions: [TextSuggestion] = []
        
        // Apply auto-corrections
        processedText = applyAutoCorrections(processedText)
        
        // Generate contextual suggestions
        suggestions = generateContextualSuggestions(for: processedText, context: context)
        
        // Apply smart capitalization
        processedText = applySmartCapitalization(processedText, context: context)
        
        return ProcessedText(text: processedText, suggestions: suggestions)
    }
    
    private func applyAutoCorrections(_ text: String) -> String {
        let settings = SmartTextSettings.shared
        guard settings.autoCorrectEnabled else { return text }
        
        var correctedText = text
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        
        for (incorrect, correct) in commonCorrections {
            if settings.enabledCorrections.contains(incorrect) {
                let pattern = "\\b\(NSRegularExpression.escapedPattern(for: incorrect))\\b"
                correctedText = correctedText.replacingOccurrences(
                    of: pattern,
                    with: correct,
                    options: [.regularExpression, .caseInsensitive]
                )
            }
        }
        
        return correctedText
    }
    
    private func generateContextualSuggestions(for text: String, context: TextContext) -> [TextSuggestion] {
        let settings = SmartTextSettings.shared
        guard settings.contextualSuggestionsEnabled else { return [] }
        
        var suggestions: [TextSuggestion] = []
        let lowercaseText = text.lowercased()
        
        // Find contextual keywords and suggest related words
        for (keyword, relatedWords) in contextualSuggestions {
            if lowercaseText.contains(keyword) {
                for word in relatedWords {
                    if !lowercaseText.contains(word) {
                        suggestions.append(TextSuggestion(
                            text: word,
                            type: .contextual,
                            confidence: 0.7
                        ))
                    }
                }
            }
        }
        
        // Add completion suggestions for partial words
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        if let lastWord = words.last, lastWord.count >= 2 {
            let completions = generateCompletions(for: lastWord)
            suggestions.append(contentsOf: completions)
        }
        
        return suggestions.prefix(5).map { $0 } // Limit to 5 suggestions
    }
    
    private func generateCompletions(for partialWord: String) -> [TextSuggestion] {
        let commonWords = [
            "the", "and", "for", "are", "but", "not", "you", "all", "can", "had", "her", "was", "one", "our", "out", "day", "get", "has", "him", "his", "how", "man", "new", "now", "old", "see", "two", "way", "who", "boy", "did", "its", "let", "put", "say", "she", "too", "use"
        ]
        
        return commonWords
            .filter { $0.hasPrefix(partialWord.lowercased()) && $0 != partialWord.lowercased() }
            .map { TextSuggestion(text: $0, type: .completion, confidence: 0.8) }
    }
    
    private func applySmartCapitalization(_ text: String, context: TextContext) -> String {
        let settings = SmartTextSettings.shared
        guard settings.smartCapitalizationEnabled else { return text }
        
        var result = text
        
        // Capitalize first letter of sentences
        let sentencePattern = "(?:^|[.!?]\\s+)([a-z])"
        result = result.replacingOccurrences(
            of: sentencePattern,
            with: { match in
                let range = match.range(at: 1)
                let letter = String(match.substring(at: 1)!).uppercased()
                return match.string.replacingCharacters(in: range, with: letter)
            },
            options: .regularExpression
        )
        
        // Capitalize proper nouns (basic implementation)
        let properNouns = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday",
                          "january", "february", "march", "april", "may", "june", "july", "august", "september", "october", "november", "december",
                          "america", "england", "france", "germany", "japan", "china", "russia", "canada", "australia"]
        
        for noun in properNouns {
            let pattern = "\\b\(noun)\\b"
            result = result.replacingOccurrences(
                of: pattern,
                with: noun.capitalized,
                options: [.regularExpression, .caseInsensitive]
            )
        }
        
        return result
    }
}

// MARK: - Supporting Types
struct ProcessedText {
    let text: String
    let suggestions: [TextSuggestion]
}

struct TextSuggestion {
    let text: String
    let type: SuggestionType
    let confidence: Double
    
    enum SuggestionType {
        case correction
        case completion
        case contextual
    }
}

enum TextContext {
    case email
    case message
    case note
    case search
    case address
    case general
    
    static func detect(from textProxy: UITextDocumentProxy) -> TextContext {
        guard let beforeInput = textProxy.documentContextBeforeInput?.lowercased() else {
            return .general
        }
        
        if beforeInput.contains("@") || beforeInput.contains("email") {
            return .email
        } else if beforeInput.contains("message") || beforeInput.contains("text") {
            return .message
        } else if beforeInput.contains("address") || beforeInput.contains("street") {
            return .address
        } else if beforeInput.contains("search") || beforeInput.contains("find") {
            return .search
        } else if beforeInput.contains("note") || beforeInput.contains("remind") {
            return .note
        }
        
        return .general
    }
}

// MARK: - Settings
class SmartTextSettings: ObservableObject {
    static let shared = SmartTextSettings()
    
    @Published var autoCorrectEnabled: Bool {
        didSet {
            UserDefaults.standard.set(autoCorrectEnabled, forKey: "auto_correct_enabled")
        }
    }
    
    @Published var contextualSuggestionsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(contextualSuggestionsEnabled, forKey: "contextual_suggestions_enabled")
        }
    }
    
    @Published var smartCapitalizationEnabled: Bool {
        didSet {
            UserDefaults.standard.set(smartCapitalizationEnabled, forKey: "smart_capitalization_enabled")
        }
    }
    
    @Published var enabledCorrections: Set<String> {
        didSet {
            UserDefaults.standard.set(Array(enabledCorrections), forKey: "enabled_corrections")
        }
    }
    
    private init() {
        autoCorrectEnabled = UserDefaults.standard.object(forKey: "auto_correct_enabled") as? Bool ?? true
        contextualSuggestionsEnabled = UserDefaults.standard.object(forKey: "contextual_suggestions_enabled") as? Bool ?? true
        smartCapitalizationEnabled = UserDefaults.standard.object(forKey: "smart_capitalization_enabled") as? Bool ?? true
        
        let savedCorrections = UserDefaults.standard.stringArray(forKey: "enabled_corrections") ?? []
        enabledCorrections = Set(savedCorrections)
        
        // Enable common corrections by default
        if enabledCorrections.isEmpty {
            enabledCorrections = Set(["to", "there", "your", "its", "then"])
        }
    }
}

// MARK: - SwiftUI Settings View
import SwiftUI

struct SmartTextSettingsView: View {
    @ObservedObject private var settings = SmartTextSettings.shared
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Smart Features")) {
                    Toggle("Auto-Correct", isOn: $settings.autoCorrectEnabled)
                    Toggle("Contextual Suggestions", isOn: $settings.contextualSuggestionsEnabled)
                    Toggle("Smart Capitalization", isOn: $settings.smartCapitalizationEnabled)
                }
                
                if settings.autoCorrectEnabled {
                    Section(header: Text("Auto-Corrections"),
                           footer: Text("Select which common corrections to apply automatically.")) {
                        ForEach(commonCorrectionPairs, id: \.0) { incorrect, correct in
                            CorrectionToggle(
                                incorrect: incorrect,
                                correct: correct,
                                settings: settings
                            )
                        }
                    }
                }
            }
            .navigationTitle("Smart Text")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var commonCorrectionPairs: [(String, String)] {
        [
            ("to", "too"),
            ("there", "their"),
            ("your", "you're"),
            ("its", "it's"),
            ("then", "than"),
            ("weather", "whether"),
            ("accept", "except"),
            ("effect", "affect"),
            ("loose", "lose")
        ]
    }
}

struct CorrectionToggle: View {
    let incorrect: String
    let correct: String
    @ObservedObject var settings: SmartTextSettings
    
    var body: some View {
        Toggle("\(incorrect) → \(correct)", isOn: Binding(
            get: { settings.enabledCorrections.contains(incorrect) },
            set: { isEnabled in
                if isEnabled {
                    settings.enabledCorrections.insert(incorrect)
                } else {
                    settings.enabledCorrections.remove(incorrect)
                }
            }
        ))
    }
}

// MARK: - Extensions
extension String {
    func replacingOccurrences(of pattern: String, with template: (NSTextCheckingResult) -> String, options: NSString.CompareOptions) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return self }
        
        let range = NSRange(startIndex..., in: self)
        let matches = regex.matches(in: self, options: [], range: range).reversed()
        
        var result = self
        for match in matches {
            let replacement = template(match)
            if let swiftRange = Range(match.range, in: result) {
                result.replaceSubrange(swiftRange, with: replacement)
            }
        }
        
        return result
    }
}

extension NSTextCheckingResult {
    func substring(at index: Int) -> Substring? {
        guard index < numberOfRanges else { return nil }
        let range = self.range(at: index)
        guard range.location != NSNotFound else { return nil }
        
        // This is a simplified implementation - in real usage you'd need the original string
        return nil
    }
    
    var string: String {
        // This would need to be implemented with access to the original string
        return ""
    }
}