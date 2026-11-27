import Foundation

// Ses tınıları, olay sesleri ve arka plan müziği (`GameConfig.json` → `audio`).
extension AppConfig {
    /// Bir tını: üst harmonikler [oran, genlik, ek sönüm], genel sönüm, atak; isteğe bağlı perde kayması
    /// (su damlası), koro (iki ses arasında cent farkı) ve oktav kaydırma.
    struct Timbre: Decodable, Sendable {
        let partials: [[Double]]
        let decay: Double
        let attackMs: Double
        var glide: Double?
        var chorusCents: Double?
        var octave: Int?
    }

    /// Arka plan müziği (kodla bestelenir, `MusicComposer`): karışımdaki ses, geçiş süresi, uzunluk (bar),
    /// akor yürüyüşü (yarım ses), melodide sus olasılığı, katmanların seviyeleri, haritanın tınısı ve tınıya göre tempo.
    struct Music: Decodable, Sendable {
        let mixVolume: Double
        let volume: Double
        let fadeSec: Double
        let bars: Int
        let progression: [Int]
        let melodyRest: Double
        let padLevel: Double
        let bassLevel: Double
        let melodyLevel: Double
        let mapTimbre: String
        let defaultTempo: Double
        let tempos: [String: Double]
    }

    /// Olay sesleri: notalar taban notaya göre yarım ses, adımlar milisaniye.
    struct AudioEvents: Decodable, Sendable {
        let swipeVolume: Double
        let tapVolume: Double
        let starSemitones: [Int]
        let starStepMs: Double
        let unlockSemitones: [Int]
        let unlockStepMs: Double
        let gameOverSemitones: [Int]
        let gameOverStepMs: Double
        let undoSemitones: [Int]
        let undoStepMs: Double
    }
}
