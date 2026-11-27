import Foundation
import GameCore

/// `GameConfig.json`'ın uygulama tarafı: oyun kuralları (GameCore) ve ekran ayarları.
struct AppConfig: Sendable {
    struct Input: Decodable, Sendable {
        let swipeMinDistancePt: Double
        let queuedSwipesMax: Int
    }

    /// Animasyon değerleri (belge 3.6 ve 6.3). Süreler ms ya da sn olarak adlarında belirtilir.
    struct Animation: Decodable, Sendable {
        let slideMs: Double
        let popMs: Double
        let popFromScale: Double
        let popOvershootScale: Double
        let joyDurationSec: Double
        let breathCycleSec: Double
        /// Nefeste ulaşılan [yatay, dikey] ölçek.
        let breathScale: [Double]
        /// Göz kırpma aralığı [en az, en çok] saniye.
        let blinkIntervalSec: [Double]
        let blinkScaleY: Double
        let blinkMs: Double
        let slideStretch: Double
        let landingSquash: Double
        let settleMs: Double
        let wallRecoilRatio: Double
        let tapHopRatio: Double
        let tapHopMs: Double
        let worryTrembleDeg: Double
        let worryTrembleMs: Double
        let leafSwayDeg: Double
        let leafSwayCycleSec: Double
        let crownWobbleDeg: Double
        // Ayrı katmanlı parçalar (belge 6.3): kulak, kuyruk, kanat, yüzgeç, kıskaç, ışık, dönen parça.
        let earTwitchDeg: Double
        let earTwitchIntervalSec: [Double]
        let tailWagDeg: Double
        let tailWagCycleSec: Double
        let wingFlapDeg: Double
        let wingFlapCycleSec: Double
        let finSwayDeg: Double
        let finSwayCycleSec: Double
        let clawSnapDeg: Double
        let clawIntervalSec: [Double]
        let lightMinAlpha: Double
        let lightCycleSec: Double
        let spinPeriodSec: Double

        var slideDuration: TimeInterval { slideMs / 1000 }
        var popDuration: TimeInterval { popMs / 1000 }
        var blinkDuration: TimeInterval { blinkMs / 1000 }
        var settleDuration: TimeInterval { settleMs / 1000 }
        var tapHopDuration: TimeInterval { tapHopMs / 1000 }
        var worryTrembleDuration: TimeInterval { worryTrembleMs / 1000 }
    }

    struct Worried: Decodable, Sendable {
        /// Boş hücre sayısı bu değere ya da altına inince karakterler endişelenir.
        let emptyCellsAtMost: Int
    }

    /// Ortam animasyonu (belge 6.1). Aralıklar [en az, en çok].

    struct Ambient: Decodable, Sendable {
        let spawnIntervalSec: [Double]
        let fallDurationSec: [Double]
        let alpha: [Double]
        let sizePt: [Double]
        /// Sağa sola salınım genişliği ve bir tam salınımın süresi.
        let swayPt: Double
        let swayCycleSec: Double
        /// Dönme hızı aralığı (radyan/sn).
        let spinRadPerSec: [Double]
        let maxCount: Int
        /// Uzay: yanıp sönen yıldız sayısı, bir yanıp sönme süresi, ara sıra geçen kuyruklu yıldız.
        let starCount: Int
        let twinkleSec: [Double]
        let cometIntervalSec: [Double]
        let cometSec: Double
        /// Hayvanlar: arada bir geçen kelebek ve alttaki çimen öbekleri.
        let butterflyIntervalSec: [Double]
        let butterflySec: Double
        let grassTufts: Int
        /// Deniz: alttaki dalgaların bir tur kayma süresi ve yüksekliği.
        let waveCycleSec: [Double]
        let waveHeightPt: Double
        /// Taş Devri: ateş ışığının titreme süresi.
        let glowFlickerSec: [Double]
        /// Ulaşım: şerit çizgisinin kesik uzunluğu ve bir kesiğin akma süresi.
        let laneDashPt: Double
        let laneFlowSec: Double
        /// Tatlılar: köşedeki şeker çizgili disklerin bir tur dönme süresi.
        let pinwheelPeriodSec: Double
        /// Kuşlar: bir bulutun ekranı geçme süresi. Hava: gökyüzü renk döngüsü. Spor: ışığın sahada bir tur süresi.
        let cloudCrossSec: Double
        let skyCycleSec: Double
        let spotlightTourSec: Double
        /// Binalar: bir pencerenin yanıp sönme süresi. Müzik: tuşların nabız ritmi (dakikada vuruş).
        let windowBlinkSec: [Double]
        let beatsPerMinute: Double
        /// Kış: kar yağışı sıklık çarpanı. Teknoloji: devre ışığının bir hattı geçme süresi.
        let snowRate: Double
        let circuitFlowSec: Double
    }

    /// Birleşme efekti (belge 6.2). Seviye arttıkça damla sayısı ve yayılma büyür.
    struct MergeEffect: Decodable, Sendable {
        let baseDrops: Int
        let dropsPerLevel: Int
        let durationMs: Double
        let spreadCellRatio: Double
        let spreadPerLevel: Double
        let dropSizeCellRatio: [Double]
        /// Her n. damla beyaz parıltı olur.
        let highlightEvery: Int

        var duration: TimeInterval { durationMs / 1000 }
    }

    /// Son seviye kutlaması (belge 6.2).
    struct Celebration: Decodable, Sendable {
        let shakePt: Double
        let shakeCount: Int
        let shakeStepMs: Double
        let confettiCount: Int
        let confettiDurationSec: [Double]
        let sparkleCount: Int
        let sparkleDurationSec: Double
        /// Kutlama bitmeden "Taç takıldı" penceresi açılmasın.
        let promptDelaySec: Double
        /// Yeni dünya / altın tahta duyurusunun ekranda kalma süresi.
        let announcementSec: Double

        var shakeStep: TimeInterval { shakeStepMs / 1000 }
    }

    /// Haptik desenleri (belge 7.1). Şiddet ve keskinlik 0–1.
    struct HapticTap: Decodable, Sendable {
        let intensity: Double
        let sharpness: Double
    }

    struct Haptics: Decodable, Sendable {
        let swipe: HapticTap
        /// Seviye 2 ve 6 için [en düşük, en yüksek] şiddet; arası doğrusal.
        let mergeIntensity: [Double]
        let mergeSharpness: Double
        let mergeDoubleFromLevel: Int
        let doubleGapMs: Double
        let starIntensities: [Double]
        let starGapMs: Double
        let celebrationDurationSec: Double
        let celebrationTaps: Int
        let gameOverDurationSec: Double
        let gameOverIntensity: Double
    }

    /// Kodla sentezlenen sesler (belge 7.2).
    struct Audio: Decodable, Sendable {
        let sampleRate: Double
        /// Seviye 2 notasının MIDI numarası.
        let baseMidiNote: Int
        /// Seviye 2, 3, … notalarının taban notaya uzaklığı (yarım ses).
        let scaleSemitones: [Int]
        let noteDurationSec: Double
        let noteDecay: Double
        let volume: Double
        /// Aynı hamledeki birden çok birleşme notası arasındaki gecikme.
        let chordStaggerMs: Double
        let fanfareSemitones: [Int]
        let fanfareStepMs: Double
        /// Aynı anda çalabilecek nota sayısı.
        let voices: Int
        /// Yankının ıslaklık oranı (0-100): seslere küçük bir oda havası verir.
        let reverbWetDry: Double
        /// Dünyası olmayan yerlerde (harita) ve listede olmayan dünyalarda kullanılan tını.
        let defaultTimbre: String
        let timbres: [String: Timbre]
        /// Dünyanın ses seti (`sfxSet`) → tını adı.
        let worldTimbres: [String: String]
        let events: AudioEvents
    }

    /// Game Center (belge 9.4). Ücretli Apple Developer üyeliği gelene kadar `enabled: false`.
    struct GameCenter: Decodable, Sendable {
        let enabled: Bool
        let worldLeaderboardPrefix: String
        let starsLeaderboard: String
        let achievements: [GameCenterAchievement]
    }

    /// Reklam birimleri (belge 8.3). Geliştirmede Google'ın test kimlikleri, yayın sürümünde gerçek kimlikler.
    struct AdUnits: Decodable, Sendable {
        let interstitial: String
        let rewarded: String
    }

    /// Yaş aralığı sinyalinin eşikleri: altı çocuk, bu yaş ve üstü yetişkin, arası genç.
    struct AgeGates: Decodable, Sendable {
        let child: Int
        let adult: Int
    }

    struct Ads: Decodable, Sendable {
        let ageGates: AgeGates
        let testUnits: AdUnits
        let releaseUnits: AdUnits

        /// Geliştirme sürümü her zaman test reklamı gösterir (AdMob kuralı: kendi reklamına tıklanmaz).
        var units: AdUnits {
            #if DEBUG
            testUnits
            #else
            releaseUnits
            #endif
        }
    }

    /// Ödüllü reklamın verdiği haklar (belge 8.1).
    struct Rewards: Decodable, Sendable {
        let undoPerRewardedAd: Int
        let secondChancePerRewardedAd: Int
    }

    /// iCloud eşitlemesi (belge Bölüm 15): CloudKit kapsayıcısı, kayıt adı, buluta yazmadan önce bekleme.
    struct CloudSync: Decodable, Sendable {
        let containerID: String
        let recordType: String
        let recordName: String
        let pushDelaySec: Double
    }

    /// Ebeveyn kilidi sorusu (belge 8.3): iki çarpanın [en az, en çok] aralıkları.
    struct ParentalGate: Decodable, Sendable {
        let factorA: [Int]
        let factorB: [Int]
    }

    let rules: Rules
    /// Ek modlar (belge 9): envanter, günlük görevler, giriş hediyesi.
    let engagement: EngagementRules
    let input: Input
    let animation: Animation
    let worried: Worried
    let ambient: Ambient
    let homeAmbient: HomeAmbient
    let mergeEffect: MergeEffect
    let celebration: Celebration
    let haptics: Haptics
    let audio: Audio
    let gameCenter: GameCenter
    let profile: ProfileRules
    let pro: ProRules
    let cloudSync: CloudSync
    let adRules: AdRules
    let ads: Ads
    let rewards: Rewards
    let store: Store
    let parentalGate: ParentalGate

    private struct File: Decodable {
        let input: Input
        let animation: Animation
        let worried: Worried
        let ambient: Ambient
        let homeAmbient: HomeAmbient
        let mergeEffect: MergeEffect
        let celebration: Celebration
        let haptics: Haptics
        let audio: Audio
        let gameCenter: GameCenter
        let profile: ProfileRules
        let pro: ProRules
        let cloudSync: CloudSync
        let ads: Ads
        let rewards: Rewards
        let store: Store
        let parentalGate: ParentalGate
    }

    init(data: Data) throws {
        rules = try Rules(gameConfigJSON: data)
        engagement = try EngagementRules(gameConfigJSON: data)
        let file = try JSONDecoder().decode(File.self, from: data)
        input = file.input
        animation = file.animation
        worried = file.worried
        ambient = file.ambient
        homeAmbient = file.homeAmbient
        mergeEffect = file.mergeEffect
        celebration = file.celebration
        haptics = file.haptics
        audio = file.audio
        gameCenter = file.gameCenter
        profile = file.profile
        pro = file.pro
        cloudSync = file.cloudSync
        adRules = try AdRules(gameConfigJSON: data)
        ads = file.ads
        rewards = file.rewards
        store = file.store
        parentalGate = file.parentalGate
    }

    static func loadFromBundle() throws -> AppConfig {
        guard let url = Bundle.main.url(forResource: "GameConfig", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try AppConfig(data: Data(contentsOf: url))
    }
}

/// Game Center başarımı: hangi değer, hangi eşiğe ulaşınca (belge 9.4).
struct GameCenterAchievement: Decodable, Sendable {
    enum Kind: String, Decodable, Sendable {
        case merges, stars, worldsUnlocked, crowns, collection, loginStreak, dailyTasks, powerUps, crownedWorlds
    }

    let id: String
    let kind: Kind
    let threshold: Int
}

// Ses tınıları, olay sesleri, ana ekran ortamı, profil ve mağaza.
extension AppConfig {
    struct Store: Decodable, Sendable {
        let removeAdsProductID: String
        let proProductID: String
        let boardsProductID: String
        /// Tahta paketindeki kozmetik tahtalar (`board_<ad>` görselleri, `art/boards.py`).
        let cosmeticBoards: [String]
        /// App Store uygulama kimliği (sayı). Boşken Ayarlar'da puanla/paylaş görünmez; kayıt açılınca girilir.
        let appStoreID: String
        /// Ayarlar > Hakkında bağlantıları (mağaza sayfasındakilerle aynı adresler).
        let supportURL: URL
        let privacyURL: URL
    }

    /// Doublo Pro: her gün verilen bonus güçlendirici.
    struct ProRules: Decodable, Sendable {
        let dailyReward: Reward
    }

    /// Profil: takma adın en uzun hâli.
    struct ProfileRules: Decodable, Sendable {
        let nicknameMaxLength: Int
    }

    /// Ana ekranın "ikiye katlanma" ortamı: iki daire birleşip iki kat alanlı bir daireye dönüşür.
    struct HomeAmbient: Decodable, Sendable {
        /// Haritanın tek zemin rengi ve düğme/yol vurgusu (uygulama ikonuyla uyumlu).
        let background: String
        let accent: String
        /// "Doublo" yazısının harf renkleri (sırayla; açık zeminde en az 3:1 kontrastlı).
        let titleColors: [String]
        let spawnIntervalSec: [Double]
        let mergeSec: Double
        let riseSec: Double
        let risePt: Double
        let sizePt: [Double]
        let startGapPt: Double
        let alpha: Double
        let maxGroups: Int
    }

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
