import UIKit
import AVFoundation

class AudioWaveformView: UIView {
    
    // MARK: - Properties
    private var audioRecorder: AVAudioRecorder?
    private var levelTimer: Timer?
    private var audioLevels: [Float] = []
    private let maxLevels = 50
    
    // MARK: - UI Properties
    private var waveformLayer: CAShapeLayer = CAShapeLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupWaveform()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupWaveform()
    }
    
    private func setupWaveform() {
        backgroundColor = UIColor.clear
        
        waveformLayer.strokeColor = UIColor.systemBlue.cgColor
        waveformLayer.lineWidth = 2.0
        waveformLayer.fillColor = UIColor.clear.cgColor
        waveformLayer.lineCap = .round
        waveformLayer.lineJoin = .round
        
        layer.addSublayer(waveformLayer)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        waveformLayer.frame = bounds
        updateWaveform()
    }
    
    // MARK: - Recording Control
    func startMonitoring(audioRecorder: AVAudioRecorder) {
        self.audioRecorder = audioRecorder
        audioRecorder.isMeteringEnabled = true
        
        levelTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateAudioLevel()
        }
    }
    
    func stopMonitoring() {
        levelTimer?.invalidate()
        levelTimer = nil
        audioRecorder = nil
        
        // Fade out animation
        UIView.animate(withDuration: 0.3) {
            self.waveformLayer.opacity = 0.3
        }
    }
    
    private func updateAudioLevel() {
        guard let audioRecorder = audioRecorder else { return }
        
        audioRecorder.updateMeters()
        let averagePower = audioRecorder.averagePower(forChannel: 0)
        let normalizedLevel = normalizeAudioLevel(averagePower)
        
        audioLevels.append(normalizedLevel)
        if audioLevels.count > maxLevels {
            audioLevels.removeFirst()
        }
        
        DispatchQueue.main.async {
            self.updateWaveform()
        }
    }
    
    private func normalizeAudioLevel(_ power: Float) -> Float {
        // Convert dB to 0-1 range
        let minDb: Float = -60.0
        let maxDb: Float = 0.0
        
        let clampedPower = max(minDb, min(maxDb, power))
        return (clampedPower - minDb) / (maxDb - minDb)
    }
    
    private func updateWaveform() {
        guard !audioLevels.isEmpty else { return }
        
        let path = UIBezierPath()
        let width = bounds.width
        let height = bounds.height
        let centerY = height / 2
        
        if audioLevels.count > 1 {
            let stepWidth = width / CGFloat(maxLevels - 1)
            
            for (index, level) in audioLevels.enumerated() {
                let x = CGFloat(index) * stepWidth
                let amplitude = CGFloat(level) * (height * 0.4)  // Max 40% of height
                
                let topY = centerY - amplitude
                let bottomY = centerY + amplitude
                
                if index == 0 {
                    path.move(to: CGPoint(x: x, y: centerY))
                } else {
                    path.addLine(to: CGPoint(x: x, y: topY))
                }
            }
            
            // Mirror the path for bottom half
            for (index, level) in audioLevels.enumerated().reversed() {
                let x = CGFloat(index) * stepWidth
                let amplitude = CGFloat(level) * (height * 0.4)
                let bottomY = centerY + amplitude
                
                path.addLine(to: CGPoint(x: x, y: bottomY))
            }
            
            path.close()
        }
        
        waveformLayer.path = path.cgPath
        waveformLayer.opacity = 1.0
    }
}

// MARK: - Integration Extension
extension KeyboardViewController {
    
    func addWaveformVisualization() {
        let waveformView = AudioWaveformView()
        waveformView.translatesAutoresizingMaskIntoConstraints = false
        waveformView.backgroundColor = UIColor.clear
        view.addSubview(waveformView)
        
        NSLayoutConstraint.activate([
            waveformView.centerXAnchor.constraint(equalTo: recordButton.centerXAnchor),
            waveformView.topAnchor.constraint(equalTo: recordButton.bottomAnchor, constant: 8),
            waveformView.widthAnchor.constraint(equalToConstant: 200),
            waveformView.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        // Store reference for use in recording methods
        // You would need to add this property to KeyboardViewController:
        // private var waveformView: AudioWaveformView?
    }
}