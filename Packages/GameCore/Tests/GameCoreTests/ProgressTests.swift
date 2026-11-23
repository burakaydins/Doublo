import Foundation
import Testing
@testable import GameCore

@Suite("İlerleme: yıldızlar, kilitler, altın tahta")
struct ProgressTests {
    let order = ["fruit", "animal", "sea", "space"]
    var maxPerWorld: Int { rules.starThresholds.count }

    @Test func baslangictaSadeceIlkDunyaAcik() {
        let progress = PlayerProgress()
        #expect(progress.isUnlocked("fruit", worldOrder: order, rules: rules))
        #expect(!progress.isUnlocked("animal", worldOrder: order, rules: rules))
        #expect(!progress.isUnlocked("space", worldOrder: order, rules: rules))
        #expect(progress.totalStars == 0)
    }

    @Test func listedeOlmayanDunyaKilitli() {
        #expect(!PlayerProgress().isUnlocked("yok", worldOrder: order, rules: rules))
    }

    @Test func yeterliYildizSiradakiDunyayiAcar() {
        var progress = PlayerProgress()
        let update = progress.record(stars: rules.unlockNextWorldAt, score: 100, in: "fruit", worldOrder: order, rules: rules)
        #expect(update.newlyUnlocked == ["animal"])
        #expect(progress.isUnlocked("animal", worldOrder: order, rules: rules))
        #expect(!progress.isUnlocked("sea", worldOrder: order, rules: rules))
    }

    @Test func yildizsizKayitKilitAcmaz() {
        var progress = PlayerProgress()
        let update = progress.record(stars: 0, score: 50, in: "fruit", worldOrder: order, rules: rules)
        #expect(update.newlyUnlocked.isEmpty)
        #expect(update.newStars == 0)
        #expect(!progress.isUnlocked("animal", worldOrder: order, rules: rules))
    }

    @Test func ayniDunyaIkinciKezAcilmisSayilmaz() {
        var progress = PlayerProgress()
        _ = progress.record(stars: 1, score: 0, in: "fruit", worldOrder: order, rules: rules)
        let second = progress.record(stars: 2, score: 0, in: "fruit", worldOrder: order, rules: rules)
        #expect(second.newlyUnlocked.isEmpty)
        #expect(second.newStars == 1)
    }

    @Test func yildizlarAslaAzalmazVeEnIyiSkorKalir() {
        var progress = PlayerProgress()
        _ = progress.record(stars: 3, score: 900, in: "fruit", worldOrder: order, rules: rules)
        let update = progress.record(stars: 1, score: 200, in: "fruit", worldOrder: order, rules: rules)
        #expect(update.newStars == 0)
        #expect(progress.stars(in: "fruit") == 3)
        #expect(progress.bestScore(in: "fruit") == 900)
    }

    @Test func yildizSayisiEsikSayisiniAsamaz() {
        var progress = PlayerProgress()
        _ = progress.record(stars: maxPerWorld + 5, score: 0, in: "fruit", worldOrder: order, rules: rules)
        #expect(progress.stars(in: "fruit") == maxPerWorld)
    }

    @Test func toplamYildizDunyaSayisindanHesaplanir() {
        #expect(PlayerProgress.maxStars(worldCount: order.count, rules: rules) == order.count * maxPerWorld)
        #expect(PlayerProgress.maxStars(worldCount: 20, rules: rules) == 20 * maxPerWorld)
    }

    @Test func butunYildizlarAltinTahtayiBirKezVerir() {
        var progress = PlayerProgress()
        var earned: [Bool] = []
        for id in order {
            let update = progress.record(stars: maxPerWorld, score: 0, in: id, worldOrder: order, rules: rules)
            earned.append(update.goldenBoardEarned)
        }
        #expect(earned == [false, false, false, true])
        #expect(progress.goldenBoardEarned)
        let again = progress.record(stars: maxPerWorld, score: 10, in: "space", worldOrder: order, rules: rules)
        #expect(!again.goldenBoardEarned)
    }

    @Test func yeniDunyaEklenincAltinTahtaGeriAlinmaz() {
        var progress = PlayerProgress()
        for id in order {
            _ = progress.record(stars: maxPerWorld, score: 0, in: id, worldOrder: order, rules: rules)
        }
        // Güncellemeyle yeni dünya geldi: toplam artar, kazanılmış ödül kalır.
        let longer = order + ["tech"]
        #expect(progress.totalStars < PlayerProgress.maxStars(worldCount: longer.count, rules: rules))
        #expect(progress.goldenBoardEarned)
        #expect(progress.isUnlocked("tech", worldOrder: longer, rules: rules))
    }

    @Test func eskiKayittanTasima() {
        let crowned = GameState(board: .make([[11, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]), seed: 1)
        let small = GameState(board: .make([[7, 2, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]), seed: 2)
        let progress = PlayerProgress.migrated(
            bestScores: ["fruit": 14048, "animal": 300],
            games: ["fruit": crowned, "animal": small],
            rules: rules
        )
        #expect(progress.stars(in: "fruit") == maxPerWorld)
        #expect(progress.stars(in: "animal") == Stars.count(forMaxLevel: 7, thresholds: rules.starThresholds))
        #expect(progress.bestScore(in: "fruit") == 14048)
        #expect(progress.bestScore(in: "animal") == 300)
        #expect(progress.isUnlocked("animal", worldOrder: order, rules: rules))
    }

    @Test func kaydedilipGeriOkunur() throws {
        var progress = PlayerProgress()
        _ = progress.record(stars: 2, score: 512, in: "fruit", worldOrder: order, rules: rules)
        let data = try JSONEncoder().encode(progress)
        let decoded = try JSONDecoder().decode(PlayerProgress.self, from: data)
        #expect(decoded == progress)
    }

    @Test func kilitEsigiYapilandirmadanGelir() {
        #expect(rules.unlockNextWorldAt == 1)
    }
}
