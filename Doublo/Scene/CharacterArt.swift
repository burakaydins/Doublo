import SpriteKit
import UIKit

/// Karakter yüz ifadeleri (belge 5.2).
enum Expression: String, CaseIterable, Sendable {
    case happy, joy, wow, worried

    var eyesLayer: String { self == .joy ? "eyes_joy" : "eyes_open" }
    var mouthLayer: String { "mouth_\(rawValue)" }
}

/// Bir karakterin katman pivotları (`<asset>/anchors` veri dosyası, art/export.py üretir).
/// Koordinatlar çizim tuvalindedir: x sağa, y aşağı doğru artar.
struct CharacterAnchors: Decodable, Sendable {
    struct Eyes: Decodable, Sendable {
        let pivot: [Double]
    }

    struct Extra: Decodable, Sendable {
        let name: String
        let kind: String
        let pivot: [Double]
        let z: String

        var isBehindBody: Bool { z == "back" }
    }

    let canvas: Double
    let eyes: Eyes
    let extras: [Extra]
}

/// Karakter dokularını ve pivot verilerini asset catalog'dan yükler ve önbellekte tutar.
@MainActor
final class CharacterArtLibrary {
    static let shared = CharacterArtLibrary()

    private var textures: [String: SKTexture] = [:]
    private var missing: Set<String> = []
    private var anchorsCache: [String: CharacterAnchors] = [:]

    /// Örneğin `fruit_06` + `body` → `fruit_06/body` görseli. Yoksa `nil`.
    func texture(asset: String, layer: String) -> SKTexture? {
        let name = "\(asset)/\(layer)"
        if let cached = textures[name] { return cached }
        if missing.contains(name) { return nil }
        guard let image = UIImage(named: name) else {
            missing.insert(name)
            return nil
        }
        let texture = SKTexture(image: image)
        textures[name] = texture
        return texture
    }

    func anchors(asset: String) -> CharacterAnchors? {
        if let cached = anchorsCache[asset] { return cached }
        guard let data = NSDataAsset(name: "\(asset)/anchors")?.data,
              let decoded = try? JSONDecoder().decode(CharacterAnchors.self, from: data) else {
            return nil
        }
        anchorsCache[asset] = decoded
        return decoded
    }

    /// Karakterin final çizimi var mı? Yoksa emoji yer tutucu gösterilir.
    func hasArt(asset: String) -> Bool {
        texture(asset: asset, layer: "body") != nil && anchors(asset: asset) != nil
    }
}
