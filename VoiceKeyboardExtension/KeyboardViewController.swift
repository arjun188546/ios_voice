import UIKit
import AVFoundation

class KeyboardViewController: UIInputViewController {
    
    // MARK: - UI Components
    private let recordButton = UIButton(type: .system)
    private let statusLabel = UILabel()
    private let languageButton = UIButton(type: .system)
    private var waveformView: AudioWaveformView!
    private var suggestionScrollView: UIScrollView!
    private var suggestionStackView: UIStackView!
    private var activityIndicator: UIActivityIndicatorView?
    
    // MARK: - Core Components
    private let audioRecorder = AudioRecorder()
    private let whisperClient = WhisperClient()
    
    // MARK: - Enhancement Components
    private let voiceCommandProcessor = VoiceCommandProcessor.shared
    private let smartTextProcessor = SmartTextProcessor.shared
    private let languageManager = LanguageManager.shared
    
    // MARK: - State Management
    private var isProcessing = false

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupEnhancedUI()
        setupConstraints()
        
        // Clean up any leftover temp files
        audioRecorder.cleanupTempFiles()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateTheme()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateTheme()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        
        // Setup record button
        recordButton.translatesAutoresizingMaskIntoConstraints = false
        recordButton.setTitle("🎤 Hold to Talk", for: .normal)
        recordButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        recordButton.backgroundColor = UIColor.systemBlue
        recordButton.tintColor = UIColor.white
        recordButton.layer.cornerRadius = 12
        recordButton.layer.shadowColor = UIColor.black.cgColor
        recordButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        recordButton.layer.shadowOpacity = 0.1
        recordButton.layer.shadowRadius = 4
        
        // Setup status label
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        statusLabel.textColor = UIColor.secondaryLabel
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 2
        statusLabel.text = "Press and hold to record your voice"
        
        view.addSubview(recordButton)
        view.addSubview(statusLabel)
        
        setupGestureRecognizers()
    }
    
    private func setupEnhancedUI() {
        // Setup language selection button
        languageButton.translatesAutoresizingMaskIntoConstraints = false
        languageButton.setTitle(languageManager.selectedLanguage.name, for: .normal)
        languageButton.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        languageButton.backgroundColor = UIColor.systemGray5
        languageButton.tintColor = UIColor.label
        languageButton.layer.cornerRadius = 8
        languageButton.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        languageButton.addTarget(self, action: #selector(languageButtonTapped), for: .touchUpInside)
        
        // Setup waveform view
        waveformView = AudioWaveformView()
        waveformView.translatesAutoresizingMaskIntoConstraints = false
        waveformView.isHidden = true
        
        // Setup suggestion bar
        suggestionScrollView = UIScrollView()
        suggestionScrollView.translatesAutoresizingMaskIntoConstraints = false
        suggestionScrollView.showsHorizontalScrollIndicator = false
        suggestionScrollView.backgroundColor = UIColor.systemGray6
        suggestionScrollView.layer.cornerRadius = 8
        
        suggestionStackView = UIStackView()
        suggestionStackView.translatesAutoresizingMaskIntoConstraints = false
        suggestionStackView.axis = .horizontal
        suggestionStackView.spacing = 8
        suggestionStackView.distribution = .equalSpacing
        
        suggestionScrollView.addSubview(suggestionStackView)
        
        view.addSubview(languageButton)
        view.addSubview(waveformView)
        view.addSubview(suggestionScrollView)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Language button constraints
            languageButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),
            languageButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            languageButton.heightAnchor.constraint(equalToConstant: 24),
            
            // Suggestion bar constraints
            suggestionScrollView.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),
            suggestionScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            suggestionScrollView.trailingAnchor.constraint(equalTo: languageButton.leadingAnchor, constant: -8),
            suggestionScrollView.heightAnchor.constraint(equalToConstant: 32),
            
            // Suggestion stack view constraints
            suggestionStackView.topAnchor.constraint(equalTo: suggestionScrollView.topAnchor, constant: 4),
            suggestionStackView.bottomAnchor.constraint(equalTo: suggestionScrollView.bottomAnchor, constant: -4),
            suggestionStackView.leadingAnchor.constraint(equalTo: suggestionScrollView.leadingAnchor, constant: 8),
            suggestionStackView.trailingAnchor.constraint(equalTo: suggestionScrollView.trailingAnchor, constant: -8),
            suggestionStackView.heightAnchor.constraint(equalTo: suggestionScrollView.heightAnchor, constant: -8),
            
            // Waveform view constraints
            waveformView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            waveformView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            waveformView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            waveformView.heightAnchor.constraint(equalToConstant: 60),
            
            // Record button constraints
            recordButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordButton.topAnchor.constraint(equalTo: waveformView.bottomAnchor, constant: 16),
            recordButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.7),
            recordButton.heightAnchor.constraint(equalToConstant: 56),
            
            // Status label constraints
            statusLabel.topAnchor.constraint(equalTo: recordButton.bottomAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // Keyboard height constraint
            view.heightAnchor.constraint(equalToConstant: 240).withPriority(999)
        ])
    }
    
    private func setupGestureRecognizers() {
        recordButton.addTarget(self, action: #selector(recordButtonPressed), for: .touchDown)
        recordButton.addTarget(self, action: #selector(recordButtonReleased), for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])
    }
    
    @objc private func languageButtonTapped() {
        showLanguageSelector()
    }
    
    private func showLanguageSelector() {
        let alert = UIAlertController(title: "Select Language", message: nil, preferredStyle: .actionSheet)
        
        for language in VoiceLanguage.allCases {
            let action = UIAlertAction(title: language.name, style: .default) { [weak self] _ in
                self?.languageManager.selectedLanguage = language
                self?.languageButton.setTitle(language.name, for: .normal)
            }
            
            if language == languageManager.selectedLanguage {
                action.setValue(true, forKey: "checked")
            }
            
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = alert.popoverPresentationController {
            popover.sourceView = languageButton
            popover.sourceRect = languageButton.bounds
        }
        
        present(alert, animated: true)
    }
    
    private func updateTheme() {
        if traitCollection.userInterfaceStyle == .dark {
            view.backgroundColor = UIColor.systemBackground
            recordButton.layer.shadowOpacity = 0.3
        } else {
            view.backgroundColor = UIColor.systemBackground
            recordButton.layer.shadowOpacity = 0.1
        }
    }

    // MARK: - Touch Handlers
    @objc private func recordButtonPressed() {
        guard !isProcessing else { return }
        
        // Haptic feedback
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        // Request microphone permission and start recording
        audioRecorder.requestPermissionIfNeeded { [weak self] granted in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if granted {
                    self.startRecording()
                } else {
                    self.showStatusMessage("🚫 Microphone permission required", isError: true)
                }
            }
        }
    }
    
    @objc private func recordButtonReleased() {
        guard !isProcessing else { return }
        stopRecordingAndTranscribe()
    }
    
    // MARK: - Recording Methods
    private func startRecording() {
        do {
            try audioRecorder.startRecording()
            updateRecordingUI(isRecording: true)
            showWaveform(true)
            showStatusMessage("🎤 Recording... Release to stop", isError: false)
            
            // Start waveform animation
            waveformView.startRecording()
            
        } catch {
            showStatusMessage("❌ Recording failed: \(error.localizedDescription)", isError: true)
            updateRecordingUI(isRecording: false)
            showWaveform(false)
        }
    }
    
    private func stopRecordingAndTranscribe() {
        updateRecordingUI(isRecording: false)
        showWaveform(false)
        waveformView.stopRecording()
        
        guard let audioURL = audioRecorder.stopRecording() else {
            showStatusMessage("❌ No audio recorded", isError: true)
            return
        }
        
        // Check if API key is configured
        guard KeychainHelper.shared.read(key: "GROQ_API_KEY") != nil else {
            showStatusMessage("⚙️ API key not configured.\nSetup in main app.", isError: true)
            return
        }
        
        // Start transcription
        isProcessing = true
        showProcessingUI(true)
        showStatusMessage("🔄 Transcribing...", isError: false)
        
        whisperClient.transcribe(audioFileURL: audioURL, language: languageManager.selectedLanguage) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                self.isProcessing = false
                self.showProcessingUI(false)
                
                switch result {
                case .success(let text):
                    if !text.isEmpty {
                        self.processAndInsertText(text)
                        self.showStatusMessage("✅ Text inserted successfully", isError: false)
                    } else {
                        self.showStatusMessage("🔇 No speech detected", isError: true)
                    }
                    
                case .failure(let error):
                    self.handleTranscriptionError(error)
                }
                
                // Clean up audio file
                try? FileManager.default.removeItem(at: audioURL)
            }
        }
    }
    
    // MARK: - UI Updates
    private func updateRecordingUI(isRecording: Bool) {
        UIView.animate(withDuration: 0.2) {
            if isRecording {
                self.recordButton.backgroundColor = UIColor.systemRed
                self.recordButton.setTitle("🔴 Recording...", for: .normal)
                self.recordButton.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
                
                // Add pulsing animation
                let pulse = CABasicAnimation(keyPath: "transform.scale")
                pulse.fromValue = 1.0
                pulse.toValue = 1.02
                pulse.duration = 0.8
                pulse.autoreverses = true
                pulse.repeatCount = .infinity
                self.recordButton.layer.add(pulse, forKey: "pulse")
                
            } else {
                self.recordButton.backgroundColor = UIColor.systemBlue
                self.recordButton.setTitle("🎤 Hold to Talk", for: .normal)
                self.recordButton.transform = CGAffineTransform.identity
                self.recordButton.layer.removeAnimation(forKey: "pulse")
            }
        }
    }
    
    private func showProcessingUI(_ show: Bool) {
        if show {
            if activityIndicator == nil {
                let indicator = UIActivityIndicatorView(style: .medium)
                indicator.translatesAutoresizingMaskIntoConstraints = false
                view.addSubview(indicator)
                
                NSLayoutConstraint.activate([
                    indicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                    indicator.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 8)
                ])
                
                activityIndicator = indicator
            }
            activityIndicator?.startAnimating()
        } else {
            activityIndicator?.stopAnimating()
        }
    }
    
    private func showStatusMessage(_ message: String, isError: Bool) {
        statusLabel.text = message
        statusLabel.textColor = isError ? UIColor.systemRed : UIColor.secondaryLabel
        
        // Auto-reset to default message after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + (isError ? 3.0 : 2.0)) {
            if !self.isProcessing && !self.audioRecorder.isRecording {
                self.statusLabel.text = "Press and hold to record your voice"
                self.statusLabel.textColor = UIColor.secondaryLabel
            }
        }
    }
    
    private func showWaveform(_ show: Bool) {
        UIView.animate(withDuration: 0.3) {
            self.waveformView.isHidden = !show
            if show {
                self.waveformView.alpha = 1.0
            } else {
                self.waveformView.alpha = 0.0
            }
        }
    }
    
    // MARK: - Enhanced Text Processing
    private func processAndInsertText(_ rawText: String) {
        let context = TextContext.detect(from: textDocumentProxy)
        
        // Process voice commands first
        let commandSettings = VoiceCommandSettings.shared
        var processedText = rawText
        
        if commandSettings.isEnabled {
            let processed = voiceCommandProcessor.processTranscription(rawText)
            processedText = processed.text
            
            // Execute voice command actions
            voiceCommandProcessor.executeActions(processed.actions, with: textDocumentProxy)
        }
        
        // Apply smart text processing
        let smartProcessed = smartTextProcessor.processText(processedText, context: context)
        
        // Insert the processed text
        insertTranscribedText(smartProcessed.text)
        
        // Show suggestions
        showSuggestions(smartProcessed.suggestions)
    }
    
    private func showSuggestions(_ suggestions: [TextSuggestion]) {
        // Clear existing suggestions
        suggestionStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        guard !suggestions.isEmpty else {
            suggestionScrollView.isHidden = true
            return
        }
        
        suggestionScrollView.isHidden = false
        
        for suggestion in suggestions.prefix(5) {
            let button = createSuggestionButton(for: suggestion)
            suggestionStackView.addArrangedSubview(button)
        }
        
        // Auto-hide suggestions after 5 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            UIView.animate(withDuration: 0.3) {
                self.suggestionScrollView.alpha = 0.5
            }
        }
    }
    
    private func createSuggestionButton(for suggestion: TextSuggestion) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(suggestion.text, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        button.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        button.tintColor = UIColor.systemBlue
        button.layer.cornerRadius = 6
        button.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        
        button.addAction(UIAction { [weak self] _ in
            self?.textDocumentProxy.insertText(suggestion.text + " ")
            self?.showSuggestions([]) // Hide suggestions after selection
        }, for: .touchUpInside)
        
        return button
    }
    
    // MARK: - Text Insertion
    private func insertTranscribedText(_ text: String) {
        // Add a space before the text if the cursor isn't at the beginning
        // and the previous character isn't a space or newline
        var textToInsert = text
        
        if let documentContext = textDocumentProxy.documentContextBeforeInput,
           !documentContext.isEmpty,
           !documentContext.hasSuffix(" "),
           !documentContext.hasSuffix("\n") {
            textToInsert = " " + text
        }
        
        textDocumentProxy.insertText(textToInsert)
        
        // Light haptic feedback for successful insertion
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    
    // MARK: - Error Handling
    private func handleTranscriptionError(_ error: WhisperError) {
        let message: String
        
        switch error {
        case .network:
            message = "🌐 Network error. Check connection."
        case .server(let code):
            if code == 401 {
                message = "🔑 Invalid API key. Check settings."
            } else {
                message = "🚫 Server error (\(code))"
            }
        case .decoding:
            message = "⚠️ Invalid server response"
        case .noAPIKey:
            message = "⚙️ API key not found. Setup required."
        case .noAudioData:
            message = "🔇 No audio data to process"
        case .invalidResponse:
            message = "⚠️ Invalid response format"
        }
        
        showStatusMessage(message, isError: true)
    }
}

// MARK: - Extensions
extension NSLayoutConstraint {
    func withPriority(_ priority: UILayoutPriority) -> NSLayoutConstraint {
        self.priority = priority
        return self
    }
}
