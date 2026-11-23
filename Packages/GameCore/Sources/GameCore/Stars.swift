public enum Stars {
    /// Ulaşılan en yüksek seviyeye göre yıldız sayısı.
    public static func count(forMaxLevel level: Int, thresholds: [Int]) -> Int {
        thresholds.filter { level >= $0 }.count
    }
}
