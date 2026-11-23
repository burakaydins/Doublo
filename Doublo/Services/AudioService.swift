import AVFoundation
import Foundation

/// Oyun sesleri (belge 7.2).
@MainActor
protocol AudioService: AnyObject {
    /// Bir hamledeki birleşmeler: her biri seviyesine göre perdesi yükselen bir nota.
    func merges(levels: [Int])
    /// Son seviye kutlaması.
    func fanfare()
}

/// Notaları kodla sentezler (yumuşak, marimba benzeri bir ton). Ses dosyası gerekmez.
/// Oturum kategorisi `.ambient`: iPhone'un sessiz düğmesine uyar, başka uygulamanın müziğini kesmez.
@MainActor
final class SynthAudioService: AudioService {
    private let config: AppConfig.Audio
    private let settings: SettingsStore
    private let engine = AVAudioEngine()
    private var voices: [AVAudioPlayerNode] = []
    private var nextVoice = 0
    private let format: AVAudioFormat
    /// Seviyeye göre hazır nota tamponları.
    private var noteBuffers: [Int: AVAudioPCMBuffer] = [:]
    private var fanfareBuffer: AVAudioPCMBuffer?
    private var observers: [NSObjectProtocol] = []

    init(config: AppConfig.Audio, settings: SettingsStore) {
        self.config = config
        self.settings = settings
        guard let format = AVAudioFormat(standardFormatWithSampleRate: config.sampleRate, channels: 1) else {
            preconditionFailure("Ses biçimi oluşturulamadı")
        }
        self.format = format

        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)

        for _ in 0..<max(config.voices, 1) {
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            voices.append(node)
        }
        engine.mainMixerNode.outputVolume = Float(config.volume)

        for (index, semitones) in config.scaleSemitones.enumerated() {
            noteBuffers[index + 2] = makeNote(midi: config.baseMidiNote + semitones, duration: config.noteDurationSec)
        }
        fanfareBuffer = makeFanfare()
        // Motor açılışta bir kez başlar; birleşme anında ana iş parçacığı beklemez.
        _ = prepare()

        // Kulaklık takılıp çıkınca ya da kesintiden sonra motor durabilir; sonraki seste yeniden başlar.
        let center = NotificationCenter.default
        observers.append(center.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { _ = self?.prepare() }
        })
    }

    func merges(levels: [Int]) {
        let highest = noteBuffers.keys.max() ?? 0
        let buffers = levels.sorted().compactMap { noteBuffers[min($0, highest)] }
        guard !buffers.isEmpty, prepare() else { return }
        let stagger = config.chordStaggerMs / 1000
        for (index, buffer) in buffers.enumerated() {
            play(buffer, delay: Double(index) * stagger)
        }
    }

    func fanfare() {
        guard let fanfareBuffer, prepare() else { return }
        play(fanfareBuffer, delay: 0)
    }

    // MARK: - Çalma

    private func prepare() -> Bool {
        guard settings.soundEnabled else { return false }
        if engine.isRunning { return true }
        do {
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            voices.forEach { $0.play() }
            return true
        } catch {
            return false
        }
    }

    private func play(_ buffer: AVAudioPCMBuffer, delay: TimeInterval) {
        let node = voices[nextVoice]
        nextVoice = (nextVoice + 1) % voices.count
        var when: AVAudioTime?
        if delay > 0 {
            let frames = AVAudioFramePosition(delay * config.sampleRate)
            if let now = node.lastRenderTime, now.isSampleTimeValid {
                when = AVAudioTime(sampleTime: now.sampleTime + frames, atRate: config.sampleRate)
            } else {
                when = AVAudioTime(hostTime: mach_absolute_time() + AVAudioTime.hostTime(forSeconds: delay))
            }
        }
        // Sesler sürekli "çalar" durumda; yeni nota öncekini keser (durdurup başlatmak ana iş parçacığını bekletir).
        node.scheduleBuffer(buffer, at: when, options: .interrupts)
        if !node.isPlaying { node.play() }
    }

    // MARK: - Sentez

    private func frequency(midi: Int) -> Double {
        440 * pow(2, Double(midi - 69) / 12)
    }

    /// Temel ton + yumuşak üst harmonikler, hızlı atak ve üstel sönüm.
    private func makeNote(midi: Int, duration: Double) -> AVAudioPCMBuffer? {
        makeBuffer(duration: duration) { time in
            self.voice(time: time, frequency: self.frequency(midi: midi))
        }
    }

    /// Kutlama: yükselen arpej, sonunda notalar birlikte çınlar.
    private func makeFanfare() -> AVAudioPCMBuffer? {
        let step = config.fanfareStepMs / 1000
        let notes = config.fanfareSemitones.map { frequency(midi: config.baseMidiNote + $0) }
        let duration = step * Double(notes.count) + config.noteDurationSec * 2
        return makeBuffer(duration: duration) { time in
            var sample = 0.0
            for (index, frequency) in notes.enumerated() {
                let start = step * Double(index)
                guard time >= start else { break }
                sample += self.voice(time: time - start, frequency: frequency, decay: self.config.noteDecay / 2.5)
            }
            return sample / Double(max(notes.count, 1)) * 1.6
        }
    }

    private func voice(time: Double, frequency: Double, decay: Double? = nil) -> Double {
        let attack = min(time / 0.006, 1)
        let envelope = attack * exp(-time * (decay ?? config.noteDecay))
        let phase = 2 * Double.pi * frequency * time
        let tone = sin(phase) + 0.28 * sin(2 * phase) * exp(-time * 6) + 0.12 * sin(4 * phase) * exp(-time * 18)
        return tone * envelope * 0.7
    }

    private func makeBuffer(duration: Double, sample: (Double) -> Double) -> AVAudioPCMBuffer? {
        let count = AVAudioFrameCount(duration * config.sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = count
        let fadeFrames = Int(0.02 * config.sampleRate)
        for index in 0..<Int(count) {
            let time = Double(index) / config.sampleRate
            var value = sample(time)
            // Sonda tık sesi olmasın.
            let remaining = Int(count) - index
            if remaining < fadeFrames { value *= Double(remaining) / Double(fadeFrames) }
            channel[index] = Float(value)
        }
        return buffer
    }
}
