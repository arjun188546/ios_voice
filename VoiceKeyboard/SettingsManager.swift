import SwiftUI
import Combine

class SettingsManager: ObservableObject {
    @Published var isAPIKeyConfigured = false
    
    private let keychainHelper = KeychainHelper.shared
    
    func checkAPIKeyStatus() {
        isAPIKeyConfigured = keychainHelper.read(key: "GROQ_API_KEY") != nil
    }
    
    func saveAPIKey(_ apiKey: String) -> Bool {
        let success = keychainHelper.save(key: "GROQ_API_KEY", value: apiKey)
        if success {
            isAPIKeyConfigured = true
        }
        return success
    }
    
    func removeAPIKey() -> Bool {
        let success = keychainHelper.delete(key: "GROQ_API_KEY")
        if success {
            isAPIKeyConfigured = false
        }
        return success
    }
    
    func getAPIKey() -> String? {
        return keychainHelper.read(key: "GROQ_API_KEY")
    }
}

struct APIKeySetupView: View {
    @ObservedObject var settingsManager: SettingsManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var apiKey = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Image(systemName: "key.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("Groq API Key Setup")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Enter your Groq API key to enable voice transcription")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("API Key")
                        .font(.headline)
                    
                    SecureField("Enter your Groq API key", text: $apiKey)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    Text("You can get your API key from console.groq.com")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if settingsManager.isAPIKeyConfigured {
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("API Key is configured")
                                .foregroundColor(.green)
                        }
                        
                        Button("Remove Current Key") {
                            removeAPIKey()
                        }
                        .foregroundColor(.red)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
                }
                
                Spacer()
                
                VStack(spacing: 12) {
                    Button(action: saveAPIKey) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isLoading ? "Validating..." : "Save API Key")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(apiKey.isEmpty ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(apiKey.isEmpty || isLoading)
                    
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.secondary)
                }
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text("API Key Setup"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
        .onAppear {
            if let existingKey = settingsManager.getAPIKey() {
                apiKey = String(existingKey.prefix(8)) + "..." // Show partial key
            }
        }
    }
    
    private func saveAPIKey() {
        guard !apiKey.isEmpty else { return }
        
        isLoading = true
        
        // Basic validation
        if apiKey.count < 10 {
            alertMessage = "API key appears to be too short. Please check your key."
            showingAlert = true
            isLoading = false
            return
        }
        
        // Save to keychain
        let success = settingsManager.saveAPIKey(apiKey)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isLoading = false
            
            if success {
                alertMessage = "API key saved successfully!"
                showingAlert = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    presentationMode.wrappedValue.dismiss()
                }
            } else {
                alertMessage = "Failed to save API key. Please try again."
                showingAlert = true
            }
        }
    }
    
    private func removeAPIKey() {
        let success = settingsManager.removeAPIKey()
        if success {
            apiKey = ""
            alertMessage = "API key removed successfully."
            showingAlert = true
        } else {
            alertMessage = "Failed to remove API key."
            showingAlert = true
        }
    }
}

struct InstructionsView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("How to Enable Voice Keyboard")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Follow these steps to add the Voice Keyboard to your device:")
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        InstructionStep(
                            number: 1,
                            title: "Open Settings",
                            description: "Go to Settings app on your device"
                        )
                        
                        InstructionStep(
                            number: 2,
                            title: "Navigate to Keyboards",
                            description: "Tap General → Keyboard → Keyboards"
                        )
                        
                        InstructionStep(
                            number: 3,
                            title: "Add New Keyboard",
                            description: "Tap 'Add New Keyboard...'"
                        )
                        
                        InstructionStep(
                            number: 4,
                            title: "Select Voice Keyboard",
                            description: "Find and select 'Voice Keyboard' from the list"
                        )
                        
                        InstructionStep(
                            number: 5,
                            title: "Allow Full Access",
                            description: "Toggle 'Allow Full Access' for network connectivity"
                        )
                        
                        InstructionStep(
                            number: 6,
                            title: "Start Using",
                            description: "Tap the globe icon on your keyboard to switch to Voice Keyboard"
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Usage Tips")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("• Press and hold the microphone button to record")
                            Text("• Release the button to stop recording and transcribe")
                            Text("• Ensure you have a stable internet connection")
                            Text("• Grant microphone permissions when prompted")
                            Text("• Configure your Groq API key in this app first")
                        }
                        .font(.body)
                        .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Troubleshooting")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("• If keyboard doesn't appear, restart your device")
                            Text("• Check microphone permissions in Settings → Privacy")
                            Text("• Verify your API key is correctly configured")
                            Text("• Ensure you have network connectivity")
                        }
                        .font(.body)
                        .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Setup Instructions")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct InstructionStep: View {
    let number: Int
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text("\(number)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
                .background(Color.blue)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    ContentView()
}