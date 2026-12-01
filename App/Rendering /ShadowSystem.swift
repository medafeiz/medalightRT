
import Foundation
import simd

// MARK: - Shadow Quality

enum ShadowQuality: String, CaseIterable {
    case low
    case medium
    case high
    case ultra

    var mapResolution: Int {
        switch self {
        case .low: return 512
        case .medium: return 1024
        case .high: return 2048
        case .ultra: return 4096
        }
    }

    var maximumDistance: Float {
        switch self {
        case .low: return 40
        case .medium: return 70
        case .high: return 110
        case .ultra: return 160
        }
    }
}

// MARK: - Shadow Settings

struct ShadowSettings {

    var isEnabled = true

    var quality: ShadowQuality = .medium

    var strength: Float = 0.75

    var depthBias: Float = 0.0015

    var normalBias: Float = 0.02

    var softShadows = true

    var maximumDistance: Float {
        quality.maximumDistance
    }

    var mapResolution: Int {
        quality.mapResolution
    }
}

// MARK: - Shadow System

final class ShadowSystem {

    private(set) var settings = ShadowSettings()

    private(set) var lightDirection = SIMD3<Float>(
        0,
        -1,
        0
    )

    // MARK: - Update

    func update(lighting: WorldLighting) {

        let direction = lighting.sunDirection

        lightDirection = simd_normalize(
            -direction
        )
    }

    // MARK: - Shadow Visibility

    func shadowStrength(
        sunlight: Float
    ) -> Float {

        guard settings.isEnabled else {
            return 0
        }

        let daylight = min(
            max(sunlight, 0),
            1
        )

        return settings.strength * daylight
    }

    // MARK: - Settings

    func setEnabled(_ enabled: Bool) {
        settings.isEnabled = enabled
    }

    func setQuality(_ quality: ShadowQuality) {
        settings.quality = quality
    }

    func setStrength(_ strength: Float) {
        settings.strength = min(
            max(strength, 0),
            1
        )
    }

    func setDepthBias(_ bias: Float) {
        settings.depthBias = max(0, bias)
    }

    func setNormalBias(_ bias: Float) {
        settings.normalBias = max(0, bias)
    }

    func setSoftShadows(_ enabled: Bool) {
        settings.softShadows = enabled
    }

    func resetSettings() {
        settings = ShadowSettings()
    }
}
