import Foundation
import Observation

@Observable
@MainActor
final class AppSettings {
    var soundEnabled: Bool
    var hapticsEnabled: Bool

    @ObservationIgnored private let sounds = SoundPlayer()

    private enum Key {
        static let sound = "settings.soundEnabled"
        static let haptics = "settings.hapticsEnabled"
    }

    init() {
        let defaults = UserDefaults.standard
        defaults.register(defaults: [
            Key.sound: true,
            Key.haptics: true
        ])
        soundEnabled = defaults.bool(forKey: Key.sound)
        hapticsEnabled = defaults.bool(forKey: Key.haptics)
    }

    func playTap() {
        guard soundEnabled else { return }
        sounds.playTap()
    }

    var snapshot: Snapshot {
        Snapshot(sound: soundEnabled, haptics: hapticsEnabled)
    }

    struct Snapshot: Equatable {
        let sound: Bool
        let haptics: Bool
    }

    func persist() {
        let defaults = UserDefaults.standard
        defaults.set(soundEnabled, forKey: Key.sound)
        defaults.set(hapticsEnabled, forKey: Key.haptics)
    }
}
