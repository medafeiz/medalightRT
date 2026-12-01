
import Foundation
import simd

// MARK: - Reflection Quality

enum ReflectionQuality: String, CaseIterable {
    case low
    case medium
    case high
    case ultra

    var resolutionScale: Float {
        switch self {
        case .low: return 0.25
        case .medium: return 0.5
        case .high: return 0.75
        case .ultra: return 1.0
        }
    }

    var rayStepCount: Int {
        switch self {
        case .low: return 8
        case .medium: return 16
        case .high: return 32
        case .ultra: return 64
        }
    }
}

// MARK: - Reflection Settings

struct ReflectionSettings {

    var isEnabled = true

    var quality: ReflectionQuality = .medium

    var strength: Float = 0.7

    var smoothness: Float = 0.85

    var fresnelPower: Float = 5.0

    var waterReflections = true

    var blockReflections = false

    var resolutionScale: Float {
        quality.resolutionScale
    }

    var rayStepCount: Int {
        quality.rayStepCount
    }
}

// MARK: - Reflection System

final class ReflectionSystem {

    private(set) var settings = ReflectionSettings()

    // MARK: - Fresnel

    func fresnel(
        normal: SIMD3<Float>,
        viewDirection: SIMD3<Float>
    ) -> Float {

        let n = simd_normalize(normal)
        let v = simd_normalize(viewDirection)

        let cosine = min(
            max(abs(simd_dot(n, v)), 0),
            1
        )

        let factor = 1 - cosine

        return pow(
            factor,
            settings.fresnelPower
        )
    }

    // MARK: - Reflection Strength

    func reflectionStrength(
        normal: SIMD3<Float>,
        viewDirection: SIMD3<Float>
    ) -> Float {

        guard settings.isEnabled else {
            return 0
        }

        let fresnelValue = fresnel(
            normal: normal,
            viewDirection: viewDirection
        )

        return min(
            max(
                settings.strength * fresnelValue,
                0
            ),
            1
        )
    }

    // MARK: - Reflection Color

    func blend(
        surfaceColor: SIMD3<Float>,
        reflectionColor: SIMD3<Float>,
        normal: SIMD3<Float>,
        viewDirection: SIMD3<Float>
    ) -> SIMD3<Float> {

        let amount = reflectionStrength(
            normal: normal,
            viewDirection: viewDirection
        )

        return surfaceColor
            + (reflectionColor - surfaceColor) * amount
    }

    // MARK: - Settings

    func setEnabled(_ enabled: Bool) {
        settings.isEnabled = enabled
    }

    func setQuality(_ quality: ReflectionQuality) {
        settings.quality = quality
    }

    func setStrength(_ strength: Float) {
        settings.strength = min(
            max(strength, 0),
            1
        )
    }

    func setSmoothness(_ smoothness: Float) {
        settings.smoothness = min(
            max(smoothness, 0),
            1
        )
    }

    func setFresnelPower(_ power: Float) {
        settings.fresnelPower = max(0.1, power)
    }

    func resetSettings() {
        settings = ReflectionSettings()
    }
}
