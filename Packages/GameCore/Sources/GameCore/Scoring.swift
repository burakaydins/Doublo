public enum Scoring {
    /// Birleşmeyle oluşan seviyenin 2048 karşılığı kadar puan (seviye N → 2^N).
    public static func points(forCreatedLevel level: Int) -> Int {
        1 << level
    }
}
