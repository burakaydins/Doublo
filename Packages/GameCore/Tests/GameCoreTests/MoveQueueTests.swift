import Testing
@testable import GameCore

@Suite("Kaydırma kuyruğu")
struct MoveQueueTests {
    @Test func bostaykenHemenCalisir() {
        var queue = MoveQueue(capacity: 1)
        #expect(queue.submit(.left) == .left)
        #expect(queue.isBusy)
    }

    @Test func mesgulkenBirTaneBekletir() {
        var queue = MoveQueue(capacity: 1)
        _ = queue.submit(.left)
        #expect(queue.submit(.up) == nil)
        // Kuyruk dolu: fazlası atılır
        #expect(queue.submit(.right) == nil)
        #expect(queue.finish() == .up)
        #expect(queue.isBusy)
        #expect(queue.finish() == nil)
        #expect(!queue.isBusy)
    }

    @Test func kapasiteSifirsaBeklemez() {
        var queue = MoveQueue(capacity: 0)
        _ = queue.submit(.left)
        #expect(queue.submit(.up) == nil)
        #expect(queue.finish() == nil)
        #expect(queue.submit(.down) == .down)
    }

    @Test func sifirlaninca() {
        var queue = MoveQueue(capacity: 1)
        _ = queue.submit(.left)
        _ = queue.submit(.up)
        queue.reset()
        #expect(!queue.isBusy)
        #expect(queue.submit(.down) == .down)
    }
}
