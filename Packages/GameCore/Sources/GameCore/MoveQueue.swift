/// Animasyon sürerken gelen kaydırmaları bekletir (belge 3.6). Hızlı oyuncu beklemez,
/// ama kuyruk `capacity`'yi aşarsa fazla kaydırmalar atılır.
public struct MoveQueue: Sendable {
    public let capacity: Int
    public private(set) var isBusy = false
    private var pending: [Direction] = []

    public init(capacity: Int) {
        self.capacity = max(0, capacity)
    }

    /// Yeni kaydırma. Boştaysa hemen çalıştırılacak yönü döndürür; meşgulse bekletir ve `nil` döner.
    public mutating func submit(_ direction: Direction) -> Direction? {
        guard isBusy else {
            isBusy = true
            return direction
        }
        if pending.count < capacity { pending.append(direction) }
        return nil
    }

    /// Animasyon bitti. Bekleyen kaydırma varsa onu döndürür (meşgul kalır), yoksa boşa çıkar.
    public mutating func finish() -> Direction? {
        guard !pending.isEmpty else {
            isBusy = false
            return nil
        }
        return pending.removeFirst()
    }

    public mutating func reset() {
        isBusy = false
        pending.removeAll()
    }
}
