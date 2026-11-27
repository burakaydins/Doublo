import AVFoundation
import Foundation

/// Oyun sesleri (belge 7.2). Her dünyanın tınısı (`sfxSet` → tını ailesi) ve oyunun anlarına özel kısa sesler.
@MainActor
protocol AudioService: AnyObject {
    /// Oyun ekranı açılınca: o dünyanın tınısı.
    func setWorld(sfxSet: String)
    /// Tını adıyla (önizleme sayfası).
    func setTimbre(named name: String)
    /// Kaydırma: çok hafif bir "fıs".
    func swipe()
    /// Bir hamledeki birleşmeler: her biri seviyesine göre perdesi yükselen bir nota.
    func merges(levels: [Int])
    /// Yıldız kazanıldı: yükselen üç nota.
    func starEarned()
    /// Son seviye kutlaması.
    func fanfare()
    /// Yeni dünya açıldı: hızlı, parlak arpej.
    func worldUnlocked()
    /// Oyun bitti: yumuşak, alçalan; üzmeyen.
    func gameOver()
    /// Geri al: kısa, inen iki nota.
    func undo()
    /// Menü düğmesi: kısa, yumuşak tık.
    func tap()
    /// Arka plan müziği: `nil` haritanın ezgisi, yoksa o dünyanın tınısıyla. Ayar kapalıysa susar.
    func playMusic(sfxSet: String?)
    /// Müzik ayarı değişince ya da uygulama öne gelince: ayara göre başlatır ya da susturur.
    func refreshMusic()
}

/// Sesleri kodla sentezler; ses dosyası yok. Tınılar ve olay sesleri `GameConfig.json` → `audio`.
/// Sesler küçük bir yankıdan geçer. Oturum kategorisi `.ambient`: iPhone'un sessiz düğmesine uyar,
/// başka uygulamanın müziğini kesmez.
@MainActor
final class SynthAudioService: AudioService {
    private let config: AppConfig.Audio
    private let settings: SettingsStore
    private let engine = AVAudioEngine()
    private let reverb = AVAudioUnitReverb()
    private var voices: [AVAudioPlayerNode] = []
    private var nextVoice = 0
    private let format: AVAudioFormat
    private var observers: [NSObjectProtocol] = []

    /// Bir tınının hazır tamponları (dünya değişince bir kez üretilir, sonra önbellekte).
    private struct Bank {
        var notes: [Int: AVAudioPCMBuffer] = [:]
        var star: AVAudioPCMBuffer?
        var fanfare: AVAudioPCMBuffer?
        var unlock: AVAudioPCMBuffer?
        var gameOver: AVAudioPCMBuffer?
        var undo: AVAudioPCMBuffer?
    }
    private var banks: [String: Bank] = [:]
    private var current: String
    private var swipeBuffer: AVAudioPCMBuffer?
    private var tapBuffer: AVAudioPCMBuffer?
    /// Arka plan müziği (kendi oynatıcıları ve geçişleriyle).
    private var music: MusicPlayer?

    init(config: AppConfig.Audio, settings: SettingsStore) {
        self.config = config
        self.settings = settings
        self.current = config.defaultTimbre
        guard let format = AVAudioFormat(standardFormatWithSampleRate: config.sampleRate, channels: 1) else {
            preconditionFailure("Ses biçimi oluşturulamadı")
        }
        self.format = format

        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)

        // Zincir: tek kanallı sesler → ara karıştırıcı → yankı (iki kanal) → ana karıştırıcı.
        // Yankı tek kanallı bağlanırsa bağlantı kurulmaz ve oynatıcı başlarken uygulama çöker.
        guard let stereo = AVAudioFormat(standardFormatWithSampleRate: config.sampleRate, channels: 2) else {
            preconditionFailure("Ses biçimi oluşturulamadı")
        }
        let bus = AVAudioMixerNode()
        reverb.loadFactoryPreset(.smallRoom)
        reverb.wetDryMix = Float(config.reverbWetDry)
        engine.attach(bus)
        engine.attach(reverb)
        engine.connect(reverb, to: engine.mainMixerNode, format: stereo)
        engine.connect(bus, to: reverb, format: stereo)
        for _ in 0..<max(config.voices, 1) {
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: bus, format: format)
            voices.append(node)
        }
        music = MusicPlayer(engine: engine, output: bus, format: format, config: config, settings: settings)
        engine.mainMixerNode.outputVolume = Float(config.volume)

        swipeBuffer = makeSwipe()
        tapBuffer = makeTap()
        _ = bank(for: current)
        // Motor açılışta bir kez başlar; birleşme anında ana iş parçacığı beklemez.
        _ = prepare()

        // Kulaklık takılıp çıkınca ya da kesintiden sonra motor durabilir; sonraki seste yeniden başlar.
        observers.append(NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { _ = self?.prepare() }
        })
    }

    // MARK: - Olaylar

    func setWorld(sfxSet: String) {
        setTimbre(named: config.worldTimbres[sfxSet] ?? config.defaultTimbre)
    }

    func setTimbre(named name: String) {
        current = config.timbres[name] == nil ? config.defaultTimbre : name
        _ = bank(for: current)
    }

    func swipe() {
        guard let swipeBuffer, prepare() else { return }
        play(swipeBuffer, delay: 0)
    }

    func merges(levels: [Int]) {
        let notes = bank(for: current).notes
        let highest = notes.keys.max() ?? 0
        let buffers = levels.sorted().compactMap { notes[min($0, highest)] }
        guard !buffers.isEmpty, prepare() else { return }
        let stagger = config.chordStaggerMs / 1000
        for (index, buffer) in buffers.enumerated() {
            play(buffer, delay: Double(index) * stagger)
        }
    }

    func starEarned() { playEvent(\.star, delay: config.chordStaggerMs / 1000 * 2) }
    func fanfare() { playEvent(\.fanfare, delay: 0) }
    func worldUnlocked() { playEvent(\.unlock, delay: 0) }
    func gameOver() { playEvent(\.gameOver, delay: 0) }
    func undo() { playEvent(\.undo, delay: 0) }

    func tap() {
        guard let tapBuffer, prepare() else { return }
        play(tapBuffer, delay: 0)
    }

    private func playEvent(_ key: KeyPath<Bank, AVAudioPCMBuffer?>, delay: TimeInterval) {
        guard let buffer = bank(for: current)[keyPath: key], prepare() else { return }
        play(buffer, delay: delay)
    }

    // MARK: - Çalma

    /// Ses efekti çalınabilir mi (efekt ayarı açık ve motor çalışıyor).
    private func prepare() -> Bool {
        guard settings.soundEnabled else { return false }
        return startEngine()
    }

    /// Motor efekt ya da müzikten biri açıkken çalışır.
    private func startEngine() -> Bool {
        if engine.isRunning { return true }
        do {
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            voices.forEach { $0.play() }
            music?.resume()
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

    // MARK: - Müzik

    func playMusic(sfxSet: String?) {
        let name = sfxSet.flatMap { config.worldTimbres[$0] } ?? (sfxSet == nil ? config.music.mapTimbre : config.defaultTimbre)
        music?.wanted = config.timbres[name] == nil ? config.defaultTimbre : name
        refreshMusic()
    }

    func refreshMusic() {
        guard settings.musicEnabled, startEngine() else {
            music?.refresh()
            return
        }
        music?.refresh()
    }

    // MARK: - Tınılar

    private func bank(for name: String) -> Bank {
        if let ready = banks[name] { return ready }
        guard let timbre = config.timbres[name] else { return Bank() }
        let base = config.baseMidiNote + 12 * (timbre.octave ?? 0)
        let events = config.events
        var bank = Bank()
        for (index, semitones) in config.scaleSemitones.enumerated() {
            bank.notes[index + 2] = makeSequence(timbre, midi: [base + semitones], step: 0, length: config.noteDurationSec)
        }
        bank.star = makeSequence(timbre, midi: events.starSemitones.map { base + $0 }, step: events.starStepMs / 1000,
                                 length: config.noteDurationSec * 1.4, decayScale: 0.6)
        bank.fanfare = makeSequence(timbre, midi: config.fanfareSemitones.map { base + $0 }, step: config.fanfareStepMs / 1000,
                                    length: config.noteDurationSec * 2, decayScale: 0.4, chord: true)
        bank.unlock = makeSequence(timbre, midi: events.unlockSemitones.map { base + $0 }, step: events.unlockStepMs / 1000,
                                   length: config.noteDurationSec * 1.6, decayScale: 0.5)
        bank.gameOver = makeSequence(timbre, midi: events.gameOverSemitones.map { base - 12 + $0 }, step: events.gameOverStepMs / 1000,
                                     length: config.noteDurationSec * 2, decayScale: 0.45, gain: 0.8)
        bank.undo = makeSequence(timbre, midi: events.undoSemitones.map { base + $0 }, step: events.undoStepMs / 1000,
                                 length: config.noteDurationSec * 0.6, decayScale: 1.6, gain: 0.7)
        banks[name] = bank
        return bank
    }

    private func frequency(midi: Int) -> Double {
        440 * pow(2, Double(midi - 69) / 12)
    }

    /// Notaları `step` aralıkla sırayla başlatan tek tampon. `chord`: son notada önceki notalar birlikte çınlar
    /// (kutlama). `decayScale` < 1 sesleri daha uzun çınlatır.
    private func makeSequence(_ timbre: AppConfig.Timbre, midi: [Int], step: Double, length: Double,
                              decayScale: Double = 1, gain: Double = 1, chord: Bool = false) -> AVAudioPCMBuffer? {
        guard !midi.isEmpty else { return nil }
        let frequencies = midi.map(frequency(midi:))
        let duration = step * Double(frequencies.count - 1) + length
        let normalize = chord ? 1 / sqrt(Double(frequencies.count)) : 1
        return makeBuffer(duration: duration) { time in
            var sample = 0.0
            for (index, frequency) in frequencies.enumerated() {
                let start = step * Double(index)
                guard time >= start else { break }
                sample += self.voice(timbre, time: time - start, frequency: frequency, decayScale: decayScale)
            }
            return sample * normalize * gain
        }
    }

    /// Tek nota: üst harmoniklerin toplamı, yumuşak atak, üstel sönüm; isteğe bağlı perde kayması ve koro.
    private func voice(_ timbre: AppConfig.Timbre, time: Double, frequency: Double, decayScale: Double) -> Double {
        let attack = min(time / max(timbre.attackMs / 1000, 0.0005), 1)
        let envelope = attack * exp(-time * timbre.decay * decayScale)
        // Su damlası: perde hızla hedefe kayar.
        let glide = 1 + (timbre.glide ?? 0) * exp(-time * 28)
        let detune = pow(2, (timbre.chorusCents ?? 0) / 1200)
        var tone = 0.0
        for partial in timbre.partials where partial.count >= 2 {
            let ratio = partial[0]
            let amplitude = partial[1]
            let extraDecay = partial.count > 2 ? partial[2] : 0
            let phase = 2 * Double.pi * frequency * ratio * glide * time
            var value = sin(phase)
            if timbre.chorusCents != nil { value = (value + sin(phase * detune)) / 2 }
            tone += amplitude * value * exp(-time * extraDecay)
        }
        return tone * envelope * 0.6
    }

    /// Kaydırma: yumuşatılmış gürültü, kısa ve kısık; perdesi yok, böylece her dünyaya uyar.
    private func makeSwipe() -> AVAudioPCMBuffer? {
        var low = 0.0
        var state: UInt64 = 0x9E3779B97F4A7C15
        return makeBuffer(duration: 0.16) { time in
            state = state &* 6364136223846793005 &+ 1442695040888963407
            let noise = Double(Int64(bitPattern: state >> 11) % 2000) / 1000 - 1
            // Kesim frekansı zamanla düşer: "fıs" yumuşak biter.
            let smoothing = 0.12 + 0.25 * exp(-time * 18)
            low += (noise - low) * smoothing
            let envelope = min(time / 0.02, 1) * exp(-time * 22)
            return low * envelope * self.config.events.swipeVolume * 2.2
        }
    }

    /// Menü tıkı: çok kısa, yüksekçe bir sinüs.
    private func makeTap() -> AVAudioPCMBuffer? {
        makeBuffer(duration: 0.06) { time in
            let envelope = min(time / 0.002, 1) * exp(-time * 70)
            return sin(2 * Double.pi * 1760 * time) * envelope * self.config.events.tapVolume
        }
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
            channel[index] = Float(max(-1, min(1, value)))
        }
        return buffer
    }
}
