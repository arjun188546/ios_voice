import SwiftUI

struct ContentView: View {
    @StateObject private var settingsManager = SettingsManager()
    @State private var showingAPIKeySetup = false
    @State private var showingInstructions = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("Voice Keyboard")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Transcribe your voice to text")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Status Cards
                VStack(spacing: 16) {
                    StatusCard(
                        title: "API Configuration",
                        status: settingsManager.isAPIKeyConfigured ? .configured : .needsSetup,
                        action: {
                            showingAPIKeySetup = true
                        }
                    )
                    
                    StatusCard(
                        title: "Keyboard Installation",
                        status: .instructions,
                        action: {
                            showingInstructions = true
                        }
                    )
                }
                
                // Settings Navigation
                VStack(spacing: 12) {
                    NavigationLink(destination: VoiceCommandSettingsView()) {
                        SettingsRowView(
                            icon: "mic.badge.plus",
                            title: "Voice Commands",
                            subtitle: "Control formatting with voice"
                        )
                    }
                    
                    NavigationLink(destination: SmartTextSettingsView()) {
                        SettingsRowView(
                            icon: "brain.head.profile",
                            title: "Smart Text",
                            subtitle: "Auto-correct and suggestions"
                        )
                    }
                    
                    NavigationLink(destination: LanguageSelectorView()) {
                        SettingsRowView(
                            icon: "globe",
                            title: "Languages",
                            subtitle: "Voice recognition language"
                        )
                    }
                }
                .padding(.horizontal, 4)
                
                Spacer()
                
                // Footer
                VStack(spacing: 8) {
                    Text("Powered by Groq Whisper API")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Ensure microphone permissions are enabled")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 24)
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingAPIKeySetup) {
            APIKeySetupView(settingsManager: settingsManager)
        }
        .sheet(isPresented: $showingInstructions) {
            InstructionsView()
        }
        .onAppear {
            settingsManager.checkAPIKeyStatus()
        }
    }
}

struct StatusCard: View {
    enum Status {
        case configured
        case needsSetup
        case instructions
        
        var color: Color {
            switch self {
            case .configured: return .green
            case .needsSetup: return .orange
            case .instructions: return .blue
            }
        }
        
        var icon: String {
            switch self {
            case .configured: return "checkmark.circle.fill"
            case .needsSetup: return "exclamationmark.triangle.fill"
            case .instructions: return "info.circle.fill"
            }
        }
        
        var description: String {
            switch self {
            case .configured: return "Ready to use"
            case .needsSetup: return "Requires setup"
            case .instructions: return "Tap for instructions"
            }
        }
    }
    
    let title: String
    let status: Status
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(status.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: status.icon)
                    .font(.title2)
                    .foregroundColor(status.color)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SettingsRowView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

#Preview {
    ContentView()
}