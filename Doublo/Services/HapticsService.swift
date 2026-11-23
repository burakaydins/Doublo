import CoreHaptics
import Foundation
import UIKit

/// Oyun anlarının haptik desenleri (belge 7.1).
@MainActor
protocol HapticsService: AnyObject {
    func swipe()
    /// `level`: birleşmede doğan karakterin seviyesi.
    func merge(level: Int)
    func starEarned()
    func maxLevelReached()
    func gameOver()
}

/// Core Haptics uygulaması. Cihaz desteklemiyorsa sessizce hiçbir şey yapmaz.
@MainActor
final class CoreHapticsService: HapticsService {
    private let config: AppConfig.Haptics
    private let settings: SettingsStore
    private var engine: CHHapticEngine?
    private var players: [String: CHHapticPatternPlayer] = [:]
    /// Motor çalışıyor mu. Başlatma ana iş parçacığını bekletmesin diye hep eşzamansız yapılır;
    /// kaydırma anında motor hazır değilse o titreşim atlanır, animasyon asla beklemez.
    private var isRunning = false
    private var isStarting = false
    private var observers: [NSObjectProtocol] = []

    init(config: AppConfig.Haptics, settings: SettingsStore) {
        self.config = config
        self.settings = settings
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            let engine = try CHHapticEngine()
            engine.playsHapticsOnly = true
            // Otomatik kapanma kapalı: aksi hâlde her duraklamadan sonra ilk dokunuşta motor yeniden
            // başlar ve kaydırma takılır. Uygulama arka plana geçince sistem motoru zaten durdurur.
            engine.isAutoShutdownEnabled = false
            engine.stoppedHandler = { [weak self] _ in
                Task { @MainActor in self?.isRunning = false }
            }
            engine.resetHandler = { [weak self] in
                Task { @MainActor in
                    self?.isRunning = false
                    self?.players.removeAll()
                    self?.startEngine()
                }
            }
            self.engine = engine
        } catch {
            engine = nil
            return
        }
        startEngine()
        observers.append(NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.startEngine() }
        })
    }

    private func startEngine() {
        guard let engine, !isRunning, !isStarting else { return }
        isStarting = true
        engine.start { [weak self] error in
            Task { @MainActor in
                self?.isStarting = false
                self?.isRunning = error == nil
            }
        }
    }

    func swipe() {
        play("swipe") { [config] in
            [Self.tap(at: 0, intensity: config.swipe.intensity, sharpness: config.swipe.sharpness)]
        }
    }

    func merge(level: Int) {
        if level >= config.mergeDoubleFromLevel {
            play("merge.double") { [config] in
                let top = config.mergeIntensity.last ?? 1
                return [
                    Self.tap(at: 0, intensity: top, sharpness: config.mergeSharpness),
                    Self.tap(at: config.doubleGapMs / 1000, intensity: top, sharpness: config.mergeSharpness),
                ]
            }
            return
        }
        // Seviye 2…(çift vuruştan önceki son seviye) arasında şiddet doğrusal artar.
        let low = config.mergeIntensity.first ?? 0.5
        let high = config.mergeIntensity.last ?? 1
        let span = Double(max(config.mergeDoubleFromLevel - 1 - 2, 1))
        let progress = min(max(Double(level - 2) / span, 0), 1)
        play("merge.\(level)") { [config] in
            [Self.tap(at: 0, intensity: low + (high - low) * progress, sharpness: config.mergeSharpness)]
        }
    }

    func starEarned() {
        play("star") { [config] in
            config.starIntensities.enumerated().map { index, intensity in
                Self.tap(at: Double(index) * config.starGapMs / 1000, intensity: intensity, sharpness: 0.6)
            }
        }
    }

    func maxLevelReached() {
        play("celebration") { [config] in
            let duration = config.celebrationDurationSec
            let taps = max(config.celebrationTaps, 1)
            var events = [
                CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.45),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.25),
                    ],
                    relativeTime: 0,
                    duration: duration
                ),
            ]
            for index in 0..<taps {
                let progress = Double(index) / Double(taps)
                events.append(Self.tap(at: duration * progress, intensity: 0.6 + 0.4 * progress, sharpness: 0.7))
            }
            return events
        }
    }

    func gameOver() {
        play("gameOver") { [config] in
            let duration = config.gameOverDurationSec
            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(config.gameOverIntensity)),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.15),
                ],
                relativeTime: 0,
                duration: duration
            )
            return [event]
        } curves: { [config] in
            // Yumuşak, alçalan titreşim.
            [CHHapticParameterCurve(
                parameterID: .hapticIntensityControl,
                controlPoints: [
                    .init(relativeTime: 0, value: 1),
                    .init(relativeTime: config.gameOverDurationSec, value: 0),
                ],
                relativeTime: 0
            )]
        }
    }

    // MARK: - Yardımcılar

    private static func tap(at time: TimeInterval, intensity: Double, sharpness: Double) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(min(max(intensity, 0), 1))),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: Float(min(max(sharpness, 0), 1))),
            ],
            relativeTime: time
        )
    }

    /// Deseni ilk kullanımda kurar ve önbellekte tutar.
    private func play(
        _ key: String,
        events: () -> [CHHapticEvent],
        curves: () -> [CHHapticParameterCurve] = { [] }
    ) {
        guard settings.hapticsEnabled, let engine else { return }
        guard isRunning else {
            startEngine()
            return
        }
        do {
            let player: CHHapticPatternPlayer
            if let cached = players[key] {
                player = cached
            } else {
                player = try engine.makePlayer(with: CHHapticPattern(events: events(), parameterCurves: curves()))
                players[key] = player
            }
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            // Haptik oyunun akışını asla bozmamalı. Oynatıcı bozulduysa bir sonrakinde yeniden kurulur.
            players[key] = nil
            isRunning = false
            startEngine()
        }
    }
}
