import Foundation

enum VoiceLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case italian = "it"
    case portuguese = "pt"
    case chinese = "zh"
    case japanese = "ja"
    case korean = "ko"
    case russian = "ru"
    case arabic = "ar"
    case autoDetect = "auto"
    
    var id: String { rawValue }
    
    var name: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .italian: return "Italiano"
        case .portuguese: return "Português"
        case .chinese: return "中文"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .russian: return "Русский"
        case .arabic: return "العربية"
        case .autoDetect: return "Auto-Detect"
        }
    }
    
    var code: String {
        return self.rawValue
    }
    
    var flag: String {
        switch self {
        case .english: return "🇺🇸"
        case .spanish: return "🇪🇸"
        case .french: return "🇫🇷"
        case .german: return "🇩🇪"
        case .italian: return "🇮🇹"
        case .portuguese: return "🇵🇹"
        case .chinese: return "🇨🇳"
        case .japanese: return "🇯🇵"
        case .korean: return "🇰🇷"
        case .russian: return "🇷🇺"
        case .arabic: return "🇸🇦"
        case .hindi: return "🇮🇳"
        }
    }
}

class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    
    @Published var selectedLanguage: SupportedLanguage {
        didSet {
            saveSelectedLanguage()
        }
    }
    
    private let languageKey = "voice_keyboard_selected_language"
    
    private init() {
        if let savedLanguageCode = UserDefaults.standard.string(forKey: languageKey),
           let language = SupportedLanguage(rawValue: savedLanguageCode) {
            selectedLanguage = language
        } else {
            selectedLanguage = .english
        }
    }
    
    private func saveSelectedLanguage() {
        UserDefaults.standard.set(selectedLanguage.rawValue, forKey: languageKey)
    }
    
    func getLanguageCode() -> String {
        return selectedLanguage.rawValue
    }
}

// MARK: - SwiftUI Language Selector View
import SwiftUI

struct LanguageSelectorView: View {
    @ObservedObject private var languageManager = LanguageManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List(SupportedLanguage.allCases) { language in
                LanguageRow(
                    language: language,
                    isSelected: languageManager.selectedLanguage == language
                ) {
                    languageManager.selectedLanguage = language
                    presentationMode.wrappedValue.dismiss()
                }
            }
            .navigationTitle("Select Language")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

struct LanguageRow: View {
    let language: SupportedLanguage
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(language.flag)
                    .font(.title2)
                
                VStack(alignment: .leading) {
                    Text(language.displayName)
                        .foregroundColor(.primary)
                    Text(language.rawValue.uppercased())
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                        .fontWeight(.semibold)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Usage in ContentView
extension ContentView {
    func addLanguageSelector() -> some View {
        VStack {
            // Add to existing StatusCards section
            StatusCard(
                title: "Language Selection",
                subtitle: LanguageManager.shared.selectedLanguage.displayName,
                status: .configured,
                action: {
                    // Present language selector
                }
            )
        }
    }
}