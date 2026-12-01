
import Foundation
import simd

// MARK: - AO Quality

enum AOQuality: String, CaseIterable {
    case low
    case medium
    case high
    case ultra

    var sampleCount: Int {
        switch self {
        case .low: return 8
        case .medium: return 16
        case .high: return 32
        case .ultra: return 64
        }
    }

    var resolutionScale: Float {
        switch self {
        case .low: return 0.5
        case .medium: return 0.75
        case .high: return 1.0
        case .ultra: return 1.0
        }
    }
}

// MARK: - AO Settings

struct AOSettings {

    var isEnabled = true

    var quality: AOQuality = .medium

    var radius: Float = 1.2

    var intensity: Float = 1.1

    var bias: Float = 0.025

    var power: Float = 1.5

    var blurEnabled = true

    var blurRadius: Float = 2.0

    var sampleCount: Int {
        quality.sampleCount
    }

    var resolutionScale: Float {
        quality.resolutionScale
    }
}

// MARK: - Ambient Occlusion

final class AmbientOcclusion {

    private(set) var settings = AOSettings()

    // MARK: - AO Approximation

    func calculateOcclusion(
        normal: SIMD3<Float>,
        direction: SIMD3<Float>,
        distance: Float
    ) -> Float {

        guard settings.isEnabled else {
            return 0
        }

        guard distance < settings.radius else {
            return 0
        }

        let normalizedNormal = simd_normalize(normal)
        let normalizedDirection = simd_normalize(direction)

        let alignment = max(
            0,
            simd_dot(
                normalizedNormal,
                normalizedDirection
            )
        )

        let distanceFactor = max(
            0,
            1 - distance / settings.radius
        )

        let occlusion = alignment * distanceFactor

        return min(
            pow(
                occlusion * settings.intensity,
                settings.power
            ),
            1
        )
    }

    // MARK: - Settings

    func setEnabled(_ enabled: Bool) {
        settings.isEnabled = enabled
    }

    func setQuality(_ quality: AOQuality) {
        settings.quality = quality
    }

    func setRadius(_ radius: Float) {
        settings.radius = max(0.01, radius)
    }

    func setIntensity(_ intensity: Float) {
        settings.intensity = max(0, intensity)
    }

    func setBias(_ bias: Float) {
        settings.bias = max(0, bias)
    }

    func setPower(_ power: Float) {
        settings.power = max(0.1, power)
    }

    func setBlurEnabled(_ enabled: Bool) {
        settings.blurEnabled = enabled
    }

    func resetSettings() {
        settings = AOSettings()
    }
}
