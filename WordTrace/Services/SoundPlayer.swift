import AVFoundation

@MainActor
final class SoundPlayer {
    private let engine = AVAudioEngine()
    private let node = AVAudioPlayerNode()

    private var tap: AVAudioPCMBuffer?

    private enum Tone {
        static let sampleRate: Double = 44_100
        static let duration: Double = 0.09
        static let frequency: Float = 660
        static let decay: Float = 26
        static let level: Float = 0.5
    }

    init() {
        configureSession()
        tap = makeTapBuffer()
        startEngine()
    }

    private func configureSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    private func makeTapBuffer() -> AVAudioPCMBuffer? {
        guard
            let format = AVAudioFormat(standardFormatWithSampleRate: Tone.sampleRate, channels: 1)
        else { return nil }

        let frameCount = AVAudioFrameCount(Tone.sampleRate * Tone.duration)
        guard
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
            let samples = buffer.floatChannelData?[0]
        else { return nil }

        buffer.frameLength = frameCount
        let rate = Float(Tone.sampleRate)

        for frame in 0..<Int(frameCount) {
            let time = Float(frame) / rate
            let envelope = expf(-Tone.decay * time)
            let fundamental = sinf(2 * .pi * Tone.frequency * time)
            let octave = 0.3 * sinf(4 * .pi * Tone.frequency * time)
            samples[frame] = (fundamental + octave) * envelope * Tone.level
        }
        return buffer
    }

    private func startEngine() {
        guard let format = tap?.format else { return }
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        try? engine.start()
    }

    func playTap() {
        guard let tap, engine.isRunning else { return }
        node.scheduleBuffer(tap, at: nil, options: .interrupts)
        if !node.isPlaying { node.play() }
    }
}
