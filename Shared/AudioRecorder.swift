import Foundation
import AVFoundation

enum AudioRecorderError: Error {
    case permissionDenied
    case recordingFailed
    case audioSessionSetupFailed
    case fileCreationFailed
    
    var localizedDescription: String {
        switch self {
        case .permissionDenied:
            return "Microphone permission is required to record audio"
        case .recordingFailed:
            return "Failed to start audio recording"
        case .audioSessionSetupFailed:
            return "Failed to setup audio session"
        case .fileCreationFailed:
            return "Failed to create audio file"
        }
    }
}

class AudioRecorder: NSObject {
    private var audioRecorder: AVAudioRecorder?
    private var audioSession: AVAudioSession
    private let maxRecordingDuration: TimeInterval = 60.0 // 1 minute max
    
    override init() {
        self.audioSession = AVAudioSession.sharedInstance()
        super.init()
    }
    
    // MARK: - Permission Management
    func requestPermissionIfNeeded(completion: @escaping (Bool) -> Void) {
        switch audioSession.recordPermission {
        case .granted:
            completion(true)
        case .denied:
            completion(false)
        case .undetermined:
            audioSession.requestRecordPermission { granted in
                completion(granted)
            }
        @unknown default:
            completion(false)
        }
    }
    
    // MARK: - Recording Management
    func startRecording() throws {
        // Configure audio session
        try setupAudioSession()
        
        // Create temporary file for recording
        let documentsPath = FileManager.default.temporaryDirectory
        let audioFilename = documentsPath.appendingPathComponent("recording_\(Date().timeIntervalSince1970).m4a")
        
        // Audio recording settings optimized for speech
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16000, // Optimal for speech recognition
            AVNumberOfChannelsKey: 1, // Mono
            AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue,
            AVEncoderBitRateKey: 64000 // 64 kbps - good quality for speech
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.isMeteringEnabled = true
            
            // Start recording with maximum duration limit
            let success = audioRecorder?.record(forDuration: maxRecordingDuration) ?? false
            
            if !success {
                throw AudioRecorderError.recordingFailed
            }
            
        } catch {
            throw AudioRecorderError.recordingFailed
        }
    }
    
    func stopRecording() -> URL? {
        guard let recorder = audioRecorder, recorder.isRecording else {
            return nil
        }
        
        recorder.stop()
        let url = recorder.url
        
        // Deactivate audio session
        try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        
        return url
    }
    
    // MARK: - Audio Session Setup
    private func setupAudioSession() throws {
        do {
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            throw AudioRecorderError.audioSessionSetupFailed
        }
    }
    
    // MARK: - Utility Methods
    var isRecording: Bool {
        return audioRecorder?.isRecording ?? false
    }
    
    var currentTime: TimeInterval {
        return audioRecorder?.currentTime ?? 0
    }
    
    var averagePower: Float {
        audioRecorder?.updateMeters()
        return audioRecorder?.averagePower(forChannel: 0) ?? -160.0
    }
    
    var peakPower: Float {
        audioRecorder?.updateMeters()
        return audioRecorder?.peakPower(forChannel: 0) ?? -160.0
    }
    
    // Clean up temporary recordings
    func cleanupTempFiles() {
        let tempDirectory = FileManager.default.temporaryDirectory
        do {
            let contents = try FileManager.default.contentsOfDirectory(at: tempDirectory, includingPropertiesForKeys: nil)
            for url in contents {
                if url.pathExtension == "m4a" && url.lastPathComponent.hasPrefix("recording_") {
                    try? FileManager.default.removeItem(at: url)
                }
            }
        } catch {
            print("Failed to cleanup temp files: \(error)")
        }
    }
}

// MARK: - AVAudioRecorderDelegate
extension AudioRecorder: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            print("Recording failed to complete successfully")
        }
        
        // Deactivate audio session when recording finishes
        try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
    }
    
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error = error {
            print("Audio recording encode error: \(error.localizedDescription)")
        }
    }
}