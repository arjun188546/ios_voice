# iOS Voice-to-Text Keyboard Extension

A custom iOS keyboard extension that uses voice transcription via Groq's Whisper API to convert speech to text. This app provides a seamless voice input experience across all iOS applications that support custom keyboards.

## 🎯 Features

- **Voice-to-Text Transcription**: Convert speech to text using Groq's powerful Whisper API
- **Press-and-Hold Interface**: Intuitive recording with visual and haptic feedback
- **Secure API Key Management**: Keys stored securely in iOS Keychain
- **Dark/Light Mode Support**: Adapts to system theme automatically
- **Real-time Visual Feedback**: Pulsing animations and status indicators
- **Cross-App Compatibility**: Works in any app that supports custom keyboards
- **Efficient Audio Processing**: Optimized audio recording for speech recognition
- **Error Handling**: Comprehensive error handling with user-friendly messages

## 📋 Requirements

- **iOS 13.0 or later**
- **Xcode 15.0 or later**
- **Groq API Key** (free at [console.groq.com](https://console.groq.com))
- **Device with microphone**
- **Internet connection** for transcription

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/ios-voice-keyboard.git
cd ios-voice-keyboard
```

### 2. Open in Xcode

Open `VoiceKeyboard.xcodeproj` in Xcode.

### 3. Configure Bundle Identifiers

Update the bundle identifiers in both targets:
- **Main App**: `com.yourcompany.voicekeyboard`
- **Keyboard Extension**: `com.yourcompany.voicekeyboard.extension`

### 4. Set Development Team

In Xcode project settings, set your Apple Developer Team for both targets.

### 5. Build and Install

1. Select your target device
2. Build and run the project (⌘+R)
3. The app will install on your device

## ⚙️ Setup and Configuration

### 1. Get Groq API Key

1. Visit [console.groq.com](https://console.groq.com)
2. Sign up for a free account
3. Navigate to API Keys section
4. Create a new API key
5. Copy the generated key

### 2. Configure API Key in App

1. Open the Voice Keyboard app on your device
2. Tap "API Configuration" card
3. Enter your Groq API key
4. Tap "Save API Key"
5. Verify the "Ready to use" status appears

### 3. Enable Keyboard Extension

1. Open **Settings** app on your device
2. Navigate to **General** → **Keyboard** → **Keyboards**
3. Tap **"Add New Keyboard..."**
4. Select **"Voice Keyboard"** from the Third-Party Keyboards section
5. **Enable "Allow Full Access"** (required for network connectivity)

### 4. Grant Permissions

When first using the keyboard:
- **Microphone Permission**: Required for audio recording
- **Network Access**: Enabled through "Allow Full Access"

## 🎤 How to Use

### Basic Usage

1. Open any app with text input (Messages, Notes, Mail, etc.)
2. Tap in a text field to bring up the keyboard
3. Tap the **globe icon** (🌐) to switch to Voice Keyboard
4. **Press and hold** the microphone button
5. **Speak clearly** while holding the button
6. **Release** the button to stop recording and transcribe
7. Text will be automatically inserted at cursor position

### Tips for Best Results

- **Speak clearly** and at normal pace
- **Use good lighting** and quiet environment when possible
- **Hold the button** for the entire duration of speech
- **Wait for processing** indicator before speaking again
- **Ensure stable internet** connection for transcription

## 🏗️ Architecture

### Project Structure

```
VoiceKeyboard/
├── VoiceKeyboard/              # Main App Target
│   ├── VoiceKeyboardApp.swift  # App entry point
│   ├── ContentView.swift       # Main UI
│   ├── SettingsManager.swift   # Settings and API key management
│   └── Info.plist             # App configuration
├── VoiceKeyboardExtension/     # Keyboard Extension Target
│   ├── KeyboardViewController.swift # Main keyboard logic
│   └── Info.plist             # Extension configuration
├── Shared/                     # Shared Components
│   ├── WhisperClient.swift    # Groq API integration
│   └── AudioRecorder.swift    # Audio recording logic
└── VoiceKeyboard.xcodeproj    # Xcode project
```

### Key Components

#### `WhisperClient.swift`
- Handles Groq Whisper API integration
- Manages multipart form uploads
- Implements error handling and retry logic
- Secures API key access through Keychain

#### `AudioRecorder.swift`
- Manages `AVAudioRecorder` setup and configuration
- Handles audio session management
- Implements microphone permission requests
- Optimizes audio settings for speech recognition

#### `KeyboardViewController.swift`
- Extends `UIInputViewController`
- Implements press-and-hold gesture recognition
- Manages UI state and visual feedback
- Handles text insertion via `UITextDocumentProxy`

#### `SettingsManager.swift`
- Manages API key storage and retrieval
- Handles Keychain operations
- Provides reactive UI state management

## 🔧 Technical Details

### Audio Configuration

```swift
let settings: [String: Any] = [
    AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
    AVSampleRateKey: 16000,           // Optimal for speech
    AVNumberOfChannelsKey: 1,         // Mono recording
    AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue,
    AVEncoderBitRateKey: 64000        // 64 kbps
]
```

### API Integration

The app integrates with Groq's Whisper API using the OpenAI-compatible endpoint:

```
POST https://api.groq.com/openai/v1/audio/transcriptions
```

**Parameters:**
- `file`: Audio file (M4A format)
- `model`: `whisper-large-v3`
- `response_format`: `json`
- `language`: `en` (auto-detection supported)

### Security

- **API keys** stored securely in iOS Keychain
- **No data persistence** of audio recordings
- **Temporary files** automatically cleaned up
- **Network requests** use HTTPS only

### Performance Optimizations

- **Efficient audio encoding** (M4A, 16kHz, mono)
- **Memory management** for large audio files
- **Background processing** for transcription
- **Timeout handling** for network requests

## 🧪 Testing

### Manual Testing Checklist

- [ ] App launches successfully
- [ ] API key configuration saves properly
- [ ] Keyboard appears in Settings > Keyboards
- [ ] Microphone permission requested and granted
- [ ] Recording starts on button press
- [ ] Visual feedback (pulsing, color change) works
- [ ] Recording stops on button release
- [ ] Transcription processes correctly
- [ ] Text inserts at correct cursor position
- [ ] Error messages display for various failure scenarios
- [ ] Works in multiple apps (Messages, Notes, Safari, etc.)
- [ ] Supports both light and dark mode
- [ ] Proper cleanup of temporary files

### Test Scenarios

1. **Happy Path**: Clear speech, good connection
2. **Network Errors**: Poor/no internet connection
3. **Permission Denied**: Microphone access denied
4. **Invalid API Key**: Wrong or expired key
5. **Silent Recording**: No speech detected
6. **Long Recordings**: Test maximum duration limits
7. **Background/Foreground**: App state transitions

## 📱 Supported Devices

- **iPhone**: iOS 13.0+ (iPhone 6s and later)
- **iPad**: iOS 13.0+ (All iPad models with microphone)
- **iPod Touch**: iOS 13.0+ (7th generation with microphone)

## 🔍 Troubleshooting

### Common Issues

#### Keyboard Not Appearing
- **Solution**: Restart device after installation
- **Check**: Keyboard is added in Settings > Keyboards
- **Verify**: "Allow Full Access" is enabled

#### Microphone Permission Denied
- **Solution**: Go to Settings > Privacy > Microphone
- **Enable**: Voice Keyboard Extension
- **Restart**: The keyboard extension

#### Transcription Errors
- **Check**: Internet connectivity
- **Verify**: API key is correctly configured
- **Test**: API key at console.groq.com
- **Ensure**: Groq service is available

#### Poor Transcription Quality
- **Use**: Quiet environment
- **Speak**: Clearly and at normal pace
- **Check**: Microphone is not obstructed
- **Try**: Shorter recordings (under 30 seconds)

### Error Messages

| Error | Cause | Solution |
|-------|-------|----------|
| "🚫 Microphone permission required" | Permission denied | Enable in Privacy settings |
| "⚙️ API key not configured" | No API key set | Configure in main app |
| "🌐 Network error" | No internet | Check connection |
| "🔑 Invalid API key" | Wrong key | Verify key in console.groq.com |
| "🔇 No speech detected" | Silent recording | Speak during recording |

## 🔐 Privacy and Security

### Data Handling
- **Audio recordings** are processed locally and sent to Groq API
- **No audio data** is stored permanently on device
- **Temporary files** are immediately deleted after transcription
- **API keys** are stored securely in iOS Keychain
- **No analytics** or usage tracking implemented

### Third-Party Services
- **Groq API**: Audio data sent for transcription processing
- **Apple Services**: Standard iOS keyboard and audio framework usage

### Permissions Required
- **Microphone**: Essential for audio recording
- **Network Access**: Required for API communication (via "Allow Full Access")

## 🆕 Future Enhancements

### Planned Features
- [ ] **Offline Mode**: Local speech recognition capability
- [ ] **Multi-language Support**: Additional language options
- [ ] **Voice Commands**: Special commands for formatting
- [ ] **Customizable UI**: Keyboard themes and layouts
- [ ] **Audio Waveform**: Visual recording feedback
- [ ] **Shortcuts Integration**: Siri Shortcuts support
- [ ] **dictation Settings**: Punctuation and capitalization options

### Performance Improvements
- [ ] **Streaming Transcription**: Real-time processing
- [ ] **Audio Compression**: Improved efficiency
- [ ] **Caching**: Offline capability for common phrases
- [ ] **Battery Optimization**: Reduced power consumption

## 📄 License

MIT License - see [LICENSE](LICENSE) file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Swift coding conventions
- Add unit tests for new features
- Update documentation for API changes
- Test on multiple iOS versions
- Ensure accessibility compliance

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/ios-voice-keyboard/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/ios-voice-keyboard/discussions)
- **Email**: support@yourcompany.com

## 🙏 Acknowledgments

- **Groq**: For providing the powerful Whisper API
- **Apple**: For the iOS SDK and development tools
- **OpenAI**: For the original Whisper model
- **Community**: For testing and feedback

---

**Made with ❤️ for iOS developers who believe in the power of voice technology.**