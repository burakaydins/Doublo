import AVFoundation
import Foundation

/// Arka plan müziğini çalar: iki oynatıcı (biri susarken diğeri açılır), her birinin ses düzeyi kendi
/// karıştırıcısında; dünya değişince yumuşak geçiş. Ezgiler `MusicComposer` ile arka planda bestelenir ve saklanır.
@MainActor
final class MusicPlayer {
    /// Çalması istenen tını (harita ya da dünya).
    var wanted: String?

    private let config: AppConfig.Audio
    private let settings: SettingsStore
    private let format: AVAudioFormat
    private var players: [AVAudioPlayerNode] = []
    private var mixers: [AVAudioMixerNode] = []
    private var active = 0
    private var playing: String?
    private var buffers: [String: AVAudioPCMBuffer] = [:]
    private var composing: Set<String> = []
    private var fades: [Int: Task<Void, Never>] = [:]

    init(engine: AVAudioEngine, output: AVAudioNode, format: AVAudioFormat, config: AppConfig.Audio, settings: SettingsStore) {
        self.config = config
        self.settings = settings
        self.format = format
        for _ in 0..<2 {
            let player = AVAudioPlayerNode()
            let mixer = AVAudioMixerNode()
            engine.attach(player)
            engine.attach(mixer)
            engine.connect(player, to: mixer, format: format)
            engine.connect(mixer, to: output, format: format)
            mixer.outputVolume = 0
            players.append(player)
            mixers.append(mixer)
        }
    }

    /// Ayara ve isteğe göre başlatır, değiştirir ya da susturur. Başka bir uygulama müzik çalıyorsa susar.
    func refresh() {
        let silenced = AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint
        guard settings.musicEnabled, !silenced, let wanted else {
            fadeOut()
            return
        }
        guard wanted != playing || !players[active].isPlaying else { return }
        if buffers[wanted] != nil {
            switchTo(wanted)
        } else {
            compose(wanted)
        }
    }

    /// Motor yeniden başlayınca (kesinti, kulaklık) çalan döngü yeniden kurulur.
    func resume() {
        guard let playing else { return }
        startLoop(playing, on: active)
    }

    /// Ezgi arka planda bestelenir (yarım saniye kadar); hazır olunca hâlâ isteniyorsa çalar.
    private func compose(_ name: String) {
        guard !composing.contains(name), let timbre = config.timbres[name] else { return }
        composing.insert(name)
        let audio = config
        let music = config.music
        let tempo = music.tempos[name] ?? music.defaultTempo
        // Sabit tohum (adın harflerinden): aynı tını her açılışta aynı ezgiyi çalar.
        let seed = name.unicodeScalars.reduce(UInt64(1_469_598_103_934_665_603)) { ($0 ^ UInt64($1.value)) &* 1_099_511_628_211 }
        Task { [weak self] in
            let samples = await Task.detached(priority: .utility) {
                MusicComposer.render(timbre: timbre, audio: audio, music: music, tempo: tempo, seed: seed)
            }.value
            guard let self else { return }
            self.composing.remove(name)
            guard let buffer = self.makeBuffer(samples) else { return }
            self.buffers[name] = buffer
            if self.wanted == name { self.refresh() }
        }
    }

    private func switchTo(_ name: String) {
        let next = playing == nil ? active : 1 - active
        if playing != nil { fade(active, to: 0) }
        playing = name
        active = next
        startLoop(name, on: next)
        fade(next, to: Float(config.music.mixVolume))
    }

    private func startLoop(_ name: String, on index: Int) {
        guard let buffer = buffers[name] else { return }
        let player = players[index]
        player.stop()
        player.scheduleBuffer(buffer, at: nil, options: .loops)
        player.play()
    }

    private func fadeOut() {
        guard playing != nil else { return }
        fade(active, to: 0)
        playing = nil
    }

    /// Ses düzeyini `fadeSec` içinde yumuşakça değiştirir; sıfıra inen oynatıcı durur.
    private func fade(_ index: Int, to target: Float) {
        let mixer = mixers[index]
        let player = players[index]
        let steps = 24
        let start = mixer.outputVolume
        let stepSec = config.music.fadeSec / Double(steps)
        fades[index]?.cancel()
        fades[index] = Task { @MainActor in
            for step in 1...steps {
                try? await Task.sleep(for: .seconds(stepSec))
                if Task.isCancelled { return }
                mixer.outputVolume = start + (target - start) * Float(step) / Float(steps)
            }
            if target == 0 { player.stop() }
        }
    }

    private func makeBuffer(_ samples: [Float]) -> AVAudioPCMBuffer? {
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        samples.withUnsafeBufferPointer { source in
            if let base = source.baseAddress { channel.update(from: base, count: samples.count) }
        }
        return buffer
    }
}
