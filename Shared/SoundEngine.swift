import Foundation
import AVFoundation

/// tvOS 16.6 네이티브 AVAudioEngine 효과음 합성기 + AVSpeechSynthesizer 영어 발음기
final class SoundEngine {
    static let shared = SoundEngine()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let synthesizer = AVSpeechSynthesizer()
    private let sampleRate: Double = 44100.0
    private var isStarted = false

    private init() {
        engine.attach(player)
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.25
    }

    private func ensureStarted() {
        guard !isStarted else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            player.play()
            isStarted = true
        } catch {
            // 오디오 초기화 실패 시 크래시 방지 (무음 폴백)
        }
    }

    func playEat() {
        playSequence([(523.25, 0.07), (659.25, 0.07), (783.99, 0.11)])
    }

    func playPet() {
        playSequence([(587.33, 0.08), (880.0, 0.14)])
    }

    func playSelect() {
        playSequence([(440.0, 0.06), (554.37, 0.08)])
    }

    func playCorrect() {
        playSequence([(523.25, 0.08), (659.25, 0.08), (783.99, 0.08), (1046.5, 0.18)])
    }

    func playTryAgain() {
        playSequence([(392.0, 0.10), (349.23, 0.16)])
    }

    func playBreakAlarm() {
        playSequence([(523.25, 0.12), (659.25, 0.12), (783.99, 0.12), (1046.5, 0.25)])
    }

    func speakEnglish(_ text: String, rate: Float = 0.44) {
        ensureStarted()
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        utterance.pitchMultiplier = 1.08
        synthesizer.speak(utterance)
    }

    private func playSequence(_ notes: [(Double, Double)]) {
        ensureStarted()
        guard isStarted else { return }
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!

        for (freq, duration) in notes {
            let frameCount = AVAudioFrameCount(sampleRate * duration)
            guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { continue }
            buffer.frameLength = frameCount
            let ptr = buffer.floatChannelData![0]

            for i in 0..<Int(frameCount) {
                let t = Double(i) / sampleRate
                let env = min(1.0, Double(i) / 400.0) * max(0.0, 1.0 - (Double(i) / Double(frameCount)))
                let sample = sin(2.0 * .pi * freq * t) * 0.7 + sin(4.0 * .pi * freq * t) * 0.2
                ptr[i] = Float(sample * env)
            }
            player.scheduleBuffer(buffer, completionHandler: nil)
        }
    }
}
