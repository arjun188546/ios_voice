# 🚀 Voice Keyboard Extension - Build & Run Guide

## 📋 **Prerequisites**

### **Required Environment:**
- **macOS** (iOS development requires macOS)
- **Xcode 15.0+** 
- **iOS 13.0+** target device or simulator
- **Apple Developer Account** (for device testing)

### **API Setup:**
- **Groq API Key** (free from https://groq.com/)
- Internet connection for voice transcription

## 🛠️ **Build Instructions**

### **Step 1: Open Project in Xcode**
```bash
# Navigate to project directory
cd /path/to/voice-keyboard

# Open Xcode project
open VoiceKeyboard.xcodeproj
```

### **Step 2: Configure Build Settings**

1. **Select Project Target:**
   - Click on `VoiceKeyboard` project in navigator
   - Select `VoiceKeyboard` target (main app)

2. **Set Development Team:**
   - Go to "Signing & Capabilities"
   - Select your Apple Developer Team
   - Ensure "Automatically manage signing" is checked

3. **Configure Keyboard Extension:**
   - Select `VoiceKeyboardExtension` target
   - Set same Development Team
   - Verify Bundle Identifier follows pattern: `com.yourteam.VoiceKeyboard.VoiceKeyboardExtension`

### **Step 3: Build Project**
```bash
# Clean build folder (if needed)
Product → Clean Build Folder (Cmd+Shift+K)

# Build project
Product → Build (Cmd+B)
```

### **Step 4: Run on Simulator**
1. **Select Simulator:**
   - Choose iPhone simulator (iOS 13.0+)
   - Recommended: iPhone 14 Pro or newer

2. **Run App:**
   - Click "Run" button or press `Cmd+R`
   - App will install and launch on simulator

## 📱 **Installation & Setup**

### **Step 1: Install Keyboard Extension**
When the app launches:
1. **API Key Setup:**
   - Tap "API Configuration" 
   - Enter your Groq API key
   - Tap "Save"

2. **Enable Keyboard:**
   - Tap "Keyboard Installation"
   - Follow the installation instructions:

### **Step 2: iOS Settings Configuration**
```
iOS Settings → General → Keyboard → Keyboards → Add New Keyboard...
→ Select "Voice Keyboard" → Enable "Allow Full Access"
```

### **Step 3: Configure Enhanced Features**
Back in the Voice Keyboard app:

1. **Voice Commands:**
   - Tap "Voice Commands"
   - Enable desired command categories
   - Customize punctuation/formatting commands

2. **Smart Text:**
   - Tap "Smart Text" 
   - Enable auto-correction
   - Configure contextual suggestions
   - Set smart capitalization preferences

3. **Language Selection:**
   - Tap "Languages"
   - Choose default language
   - Test different language recognition

## 🎯 **Testing the Keyboard**

### **Step 1: Open Any Text App**
- Messages, Notes, Mail, Safari search, etc.
- Tap in a text field to bring up keyboard

### **Step 2: Switch to Voice Keyboard**
- Tap the globe icon (🌐) to cycle through keyboards
- Select "Voice Keyboard"

### **Step 3: Test Core Features**

**Basic Voice Input:**
1. **Press and hold** the microphone button
2. **Speak clearly** - you'll see the waveform visualization
3. **Release** when done - text appears automatically

**Language Testing:**
1. Tap the language button (top-right)
2. Select different language (e.g., "Español")
3. Record in that language - should transcribe correctly

**Voice Commands Testing:**
```
Say: "Hello world period new line this is amazing exclamation mark"
Result: "Hello world.
This is amazing!"
```

**Smart Text Testing:**
```
Say: "Your going to there house"
Result: "You're going to their house"
Shows suggestions: [address, home, visit]
```

### **Step 4: Advanced Features**

**Real-time Waveform:**
- Watch the waveform animate during recording
- Amplitude should match your voice volume

**Contextual Suggestions:**
- Type "email" then use voice input
- Should show email-related suggestions

**Multi-language:**
- Switch to Chinese/Spanish/French
- Voice recognition adapts automatically

## 🔧 **Troubleshooting**

### **Common Build Issues**

**"No such module" errors:**
```bash
# Clean derived data
rm -rf ~/Library/Developer/Xcode/DerivedData/*
# Rebuild project
```

**Signing Issues:**
- Ensure unique Bundle Identifier
- Check Apple Developer account status
- Verify provisioning profiles

### **Runtime Issues**

**"API Key not configured":**
- Open main app and set API key in settings
- Ensure key is saved (green checkmark appears)

**"Microphone permission denied":**
- Go to iOS Settings → Privacy → Microphone
- Enable for your test app

**Keyboard not appearing:**
- Check iOS Settings → Keyboard → Keyboards
- Ensure "Allow Full Access" is enabled
- Restart device/simulator if needed

**No voice transcription:**
- Check internet connection
- Verify API key validity at console.groq.com
- Check Xcode console for network errors

### **Performance Issues**

**Slow transcription:**
- Check network speed
- Groq API typically responds in 1-2 seconds
- Consider shorter voice recordings

**Waveform not smooth:**
- Ensure running on device (not simulator for audio)
- Check if other audio apps are interfering

## 📊 **Testing Checklist**

### **✅ Core Functionality**
- [ ] App launches successfully
- [ ] API key saves and validates
- [ ] Keyboard installs in iOS Settings  
- [ ] Voice recording works (waveform shows)
- [ ] Text transcription appears correctly
- [ ] Multiple languages work

### **✅ Enhanced Features**
- [ ] Voice commands process correctly
- [ ] Auto-corrections apply automatically  
- [ ] Contextual suggestions appear
- [ ] Language switching works
- [ ] Waveform visualizes audio levels
- [ ] Suggestions bar shows relevant items

### **✅ User Experience**
- [ ] Haptic feedback on button presses
- [ ] Smooth animations and transitions
- [ ] Error messages are clear and helpful
- [ ] Settings persist between app launches
- [ ] Dark mode works correctly

## 🚀 **Device Testing**

### **Real iPhone/iPad Testing:**
1. **Connect device** via USB
2. **Select device** in Xcode target dropdown
3. **Build and Run** (Cmd+R)
4. **Trust developer** in iOS Settings → General → VPN & Device Management
5. **Test in real apps** like Messages, Mail, Notes

### **Performance Validation:**
- Test with background apps running
- Verify memory usage in Xcode Instruments
- Check battery impact during extended use
- Test with poor network conditions

## 📈 **Production Deployment**

### **App Store Preparation:**
1. **Archive build** (Product → Archive)
2. **Upload to App Store Connect**
3. **Submit for review** with keyboard extension
4. **Include privacy policy** for microphone usage

### **Enterprise Distribution:**
- Configure enterprise provisioning profiles
- Test on multiple device types
- Document installation procedures for end users

## 🎯 **Success Criteria**

Your Voice Keyboard Extension is working correctly when:

✅ **Voice input replaces typing seamlessly**
✅ **Multi-language recognition works accurately** 
✅ **Voice commands format text automatically**
✅ **Smart corrections improve text quality**
✅ **Real-time waveform provides visual feedback**
✅ **Suggestions help speed up text entry**
✅ **Professional iOS integration feels native**

The enhanced keyboard should feel like a **premium, AI-powered voice input solution** that significantly improves typing efficiency and accuracy across all iOS apps!

---

## 💡 **Quick Start Summary**

1. **Open** `VoiceKeyboard.xcodeproj` in Xcode on macOS
2. **Build** and run on simulator/device  
3. **Configure** API key in main app
4. **Enable** keyboard in iOS Settings
5. **Test** voice input in any text field
6. **Customize** features in settings panels

**Ready to revolutionize text input on iOS!** 🎤✨