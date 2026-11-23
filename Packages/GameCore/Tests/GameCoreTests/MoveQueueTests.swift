import Testing
@testable import GameCore

@Suite("Kaydırma kuyruğu")
struct MoveQueueTests {
    @Test func bostaykenHemenCalisir() {
        var q = MoveQueue(capacity: 1)
        #expect(q.submit(.left) == .left)
        #expect(q.isBusy)
    }

    @Test func mesgulkenBirTaneBekletir() {
        var q = MoveQueue(capacity: 1)
        _ = q.submit(.left)
        #expect(q.submit(.up) == nil)
        // Kuyruk dolu: fazlası atılır
        #expect(q.submit(.right) == nil)
        #expect(q.finish() == .up)
        #expect(q.isBusy)
        #expect(q.finish() == nil)
        #expect(!q.isBusy)
    }

    @Test func kapasiteSifirsaBeklemez() {
        var q = MoveQueue(capacity: 0)
        _ = q.submit(.left)
        #expect(q.submit(.up) == nil)
        #expect(q.finish() == nil)
        #expect(q.submit(.down) == .down)
    }

    @Test func sifirlaninca() {
        var q = MoveQueue(capacity: 1)
        _ = q.submit(.left)
        _ = q.submit(.up)
        q.reset()
        #expect(!q.isBusy)
        #expect(q.submit(.down) == .down)
    }
}
