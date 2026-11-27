import Foundation

/// Arka plan müziğini kodla besteler (belge 7.2): sakin, döngüsel bir parça. Yumuşak akor zemini, alçak bas ve
/// üstünde pentatonik bir melodi; melodi dünyanın tınısıyla çalar. Ses dosyası ve lisans yok.
/// Saf hesap (ana iş parçacığı dışında çalışır); sonuç tek kanallı örnek dizisi, sonu başına kusursuz bağlanır.
enum MusicComposer {
    /// Pentatonik basamaklar (yarım ses): melodi hep uyumlu kalır, "yanlış nota" olmaz.
    private static let pentatonic = [0, 2, 4, 7, 9, 12, 14, 16]

    static func render(timbre: AppConfig.Timbre, audio: AppConfig.Audio, music: AppConfig.Music, tempo: Double,
                       seed: UInt64) -> [Float] {
        let rate = audio.sampleRate
        let beat = 60 / tempo
        let barBeats = 4
        let bars = max(music.bars, 1)
        let total = Int(Double(bars * barBeats) * beat * rate)
        var out = [Float](repeating: 0, count: total)
        var random = SplitMix(seed: seed)
        let root = audio.baseMidiNote - 12 + 12 * (timbre.octave ?? 0)

        for bar in 0..<bars {
            let chordRoot = root + music.progression[bar % music.progression.count]
            let start = Double(bar * barBeats) * beat
            // Akor zemini: kök, üçlü, beşli; yavaş atak, bar boyunca.
            let third = music.progression[bar % music.progression.count] == 9 ? 3 : 4
            for interval in [0, third, 7] {
                add(&out, at: start, rate: rate, length: Double(barBeats) * beat + 1) { time in
                    pad(time: time, frequency: frequency(chordRoot + interval), length: Double(barBeats) * beat) * music.padLevel
                }
            }
            // Bas: 1. ve 3. vuruşta kök, bir oktav aşağıda.
            for beatIndex in [0, 2] {
                add(&out, at: start + Double(beatIndex) * beat, rate: rate, length: 1.5) { time in
                    pluck(time: time, frequency: frequency(chordRoot - 12), decay: 4) * music.bassLevel
                }
            }
            // Melodi: sekizliklerde, bazıları sus; akora yakın pentatonik notalar.
            for step in 0..<(barBeats * 2) {
                guard random.nextDouble() > music.melodyRest else { continue }
                let degree = pentatonic[Int(random.nextDouble() * Double(pentatonic.count)) % pentatonic.count]
                let note = root + 12 + degree
                add(&out, at: start + Double(step) * beat / 2, rate: rate, length: 2) { time in
                    voice(timbre, time: time, frequency: frequency(note)) * music.melodyLevel
                }
            }
        }
        // Tepe değere göre ölçekle: her tını aynı yükseklikte duyulsun.
        let peak = out.reduce(Float(0)) { max($0, abs($1)) }
        if peak > 0 {
            let scale = Float(music.volume) / peak
            for index in out.indices { out[index] *= scale }
        }
        return out
    }

    /// Notayı diziye ekler; döngünün sonunu aşan kısım başa sarılır (döngü dikişsiz).
    private static func add(_ out: inout [Float], at start: Double, rate: Double, length: Double,
                            sample: (Double) -> Double) {
        let count = out.count
        let first = Int(start * rate)
        let frames = Int(length * rate)
        for frame in 0..<frames {
            out[(first + frame) % count] += Float(sample(Double(frame) / rate))
        }
    }

    private static func frequency(_ midi: Int) -> Double {
        440 * pow(2, Double(midi - 69) / 12)
    }

    /// Yumuşak zemin: yavaş açılan, bar sonunda kapanan sinüs + hafif oktav.
    private static func pad(time: Double, frequency: Double, length: Double) -> Double {
        let attack = min(time / 0.6, 1)
        let release = time > length ? exp(-(time - length) * 4) : 1
        let phase = 2 * Double.pi * frequency * time
        return (sin(phase) + 0.25 * sin(2 * phase)) * attack * release * 0.5
    }

    private static func pluck(time: Double, frequency: Double, decay: Double) -> Double {
        let attack = min(time / 0.01, 1)
        return sin(2 * Double.pi * frequency * time) * attack * exp(-time * decay)
    }

    /// Melodi notası: dünyanın tınısı (ses efektleriyle aynı harmonikler), biraz daha uzun çınlar.
    private static func voice(_ timbre: AppConfig.Timbre, time: Double, frequency: Double) -> Double {
        let attack = min(time / max(timbre.attackMs / 1000, 0.0005), 1)
        let envelope = attack * exp(-time * timbre.decay * 0.7)
        let glide = 1 + (timbre.glide ?? 0) * exp(-time * 28)
        var tone = 0.0
        for partial in timbre.partials where partial.count >= 2 {
            let extraDecay = partial.count > 2 ? partial[2] : 0
            tone += partial[1] * sin(2 * Double.pi * frequency * partial[0] * glide * time) * exp(-time * extraDecay)
        }
        return tone * envelope * 0.5
    }
}

/// Tekrarlanabilir rastgele sayı: aynı tını her açılışta aynı ezgiyi çalar.
private struct SplitMix {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func nextDouble() -> Double {
        state &+= 0x9E3779B97F4A7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        value ^= value >> 31
        return Double(value >> 11) / Double(1 << 53)
    }
}
