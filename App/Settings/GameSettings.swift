
import Foundation

// MARK: - Game Settings

struct GameSettings: Codable {

    // MARK: Controls

    var lookSensitivity: Float = 1.0
    var movementSensitivity: Float = 1.0
    var joystickSize: Float = 1.0

    var invertLookY: Bool = false
    var showJoystick: Bool = true
    var showCrosshair: Bool = true

    // MARK: Gameplay

    var fieldOfView: Float = 70.0
    var flyingEnabled: Bool = true
    var autoJump: Bool = false
    var autosaveEnabled: Bool = true
    var autosaveInterval: Double = 120.0

    // MARK: Audio

    var soundVolume: Float = 0.8
    var musicVolume: Float = 0.5
    var audioEnabled: Bool = true

    // MARK: Haptics

    var hapticsEnabled: Bool = true
    var hapticIntensity: Float = 1.0

    // MARK: Interface

    var showDebugOverlay: Bool = false
    var showCoordinates: Bool = false

    // MARK: Defaults

    static let `default` = GameSettings()
}

// MARK: - Game Settings Manager

final class GameSettingsManager {

    static let shared = GameSettingsManager()

    private let defaults = UserDefaults.standard

    private let storageKey = "MedalightRT.GameSettings"

    private(set) var settings: GameSettings

    private init() {

        if let data = defaults.data(
            forKey: storageKey
        ),
        let savedSettings = try? JSONDecoder().decode(
            GameSettings.self,
            from: data
        ) {

            settings = savedSettings

        } else {

            settings = .default
        }
    }

    // MARK: Save

    func save() {

        do {

            let data = try JSONEncoder().encode(
                settings
            )

            defaults.set(
                data,
                forKey: storageKey
            )

        } catch {

            DiagnosticLogger.shared.error(
                "Failed to save game settings: \(error)",
                category: "Settings"
            )
        }
    }

    // MARK: Update

    func update(
        _ changes: (inout GameSettings) -> Void
    ) {

        var updatedSettings = settings

        changes(&updatedSettings)

        settings = validated(updatedSettings)

        save()
    }

    // MARK: Reset

    func reset() {

        settings = .default
        save()
    }

    // MARK: Reload

    func reload() {

        guard
            let data = defaults.data(
                forKey: storageKey
            ),
            let savedSettings = try? JSONDecoder().decode(
                GameSettings.self,
                from: data
            )
        else {
            settings = .default
            return
        }

        settings = validated(savedSettings)
    }

    // MARK: Validation

    private func validated(
        _ value: GameSettings
    ) -> GameSettings {

        var result = value

        result.lookSensitivity = clamp(
            result.lookSensitivity,
            min: 0.1,
            max: 3.0
        )

        result.movementSensitivity = clamp(
            result.movementSensitivity,
            min: 0.1,
            max: 3.0
        )

        result.joystickSize = clamp(
            result.joystickSize,
            min: 0.7,
            max: 1.5
        )

        result.fieldOfView = clamp(
            result.fieldOfView,
            min: 50,
            max: 110
        )

        result.autosaveInterval = min(
            max(result.autosaveInterval, 30),
            600
        )

        result.soundVolume = clamp(
            result.soundVolume,
            min: 0,
            max: 1
        )

        result.musicVolume = clamp(
            result.musicVolume,
            min: 0,
            max: 1
        )

        result.hapticIntensity = clamp(
            result.hapticIntensity,
            min: 0,
            max: 1
        )

        return result
    }

    private func clamp(
        _ value: Float,
        min minimum: Float,
        max maximum: Float
    ) -> Float {

        min(max(value, minimum), maximum)
    }
}
