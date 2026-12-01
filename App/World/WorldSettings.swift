
import Foundation

// MARK: - World Type

enum WorldType: String, Codable, CaseIterable {
    case normal
    case flat
    case amplified
}

// MARK: - World Difficulty

enum WorldDifficulty: String, Codable, CaseIterable {
    case peaceful
    case easy
    case normal
    case hard
}

// MARK: - Weather Type

enum WeatherType: String, Codable, CaseIterable {
    case clear
    case cloudy
    case rain
    case storm
}

// MARK: - World Settings

struct WorldSettings: Codable {

    // MARK: Generation

    var seed: UInt64 = UInt64.random(
        in: 0...UInt64.max
    )

    var worldType: WorldType = .normal

    var seaLevel: Int = 8

    var terrainHeight: Int = 16

    var worldHeight: Int = 32

    // MARK: Environment

    var dayNightCycleEnabled: Bool = true

    var dayDuration: Double = 1200

    var startingTime: Float = 0.25

    var weatherEnabled: Bool = true

    var startingWeather: WeatherType = .clear

    // MARK: Gameplay

    var difficulty: WorldDifficulty = .peaceful

    var allowFlying: Bool = true

    var keepInventory: Bool = true

    var blockBreakingEnabled: Bool = true

    var blockPlacementEnabled: Bool = true

    // MARK: Saving

    var autosaveEnabled: Bool = true

    var autosaveInterval: Double = 120

    // MARK: Defaults

    static let `default` = WorldSettings()
}

// MARK: - Validation

extension WorldSettings {

    func validated() -> WorldSettings {

        var result = self

        result.seaLevel = min(
            max(result.seaLevel, 1),
            30
        )

        result.terrainHeight = min(
            max(result.terrainHeight, 4),
            28
        )

        result.worldHeight = min(
            max(result.worldHeight, 16),
            256
        )

        result.dayDuration = min(
            max(result.dayDuration, 60),
            7200
        )

        result.startingTime = min(
            max(result.startingTime, 0),
            1
        )

        result.autosaveInterval = min(
            max(result.autosaveInterval, 30),
            600
        )

        if result.seaLevel >= result.worldHeight {
            result.seaLevel = result.worldHeight - 1
        }

        if result.terrainHeight >= result.worldHeight {
            result.terrainHeight = result.worldHeight - 1
        }

        return result
    }
}
