
import Foundation
import simd

// MARK: - Water Settings

struct WaterSettings {

    var baseColor = SIMD3<Float>(
        0.08,
        0.35,
        0.62
    )

    var shallowColor = SIMD3<Float>(
        0.22,
        0.62,
        0.72
    )

    var opacity: Float = 0.82

    var waveHeight: Float = 0.12

    var waveSpeed: Float = 1.0

    var waveFrequency: Float = 0.8
}

// MARK: - Water System

final class WaterSystem {

    private(set) var settings = WaterSettings()

    private(set) var elapsedTime: Float = 0

    var isAnimationEnabled = true

    // MARK: - Update

    func update(deltaTime: Float) {

        guard isAnimationEnabled else {
            return
        }

        guard deltaTime > 0 else {
            return
        }

        elapsedTime += deltaTime * settings.waveSpeed

        if elapsedTime > 10000 {
            elapsedTime = elapsedTime.truncatingRemainder(
                dividingBy: 10000
            )
        }
    }

    // MARK: - Wave Height

    func surfaceHeight(
        atX x: Float,
        z: Float,
        baseHeight: Float
    ) -> Float {

        let time = elapsedTime
        let frequency = settings.waveFrequency

        let wave1 = sin(
            x * frequency + time
        )

        let wave2 = cos(
            z * frequency * 0.8 - time * 0.7
        )

        let wave3 = sin(
            (x + z) * frequency * 0.5 + time * 0.45
        )

        let combinedWave =
            (wave1 + wave2 + wave3) / 3

        return baseHeight
            + combinedWave * settings.waveHeight
    }

    // MARK: - Surface Normal

    func surfaceNormal(
        atX x: Float,
        z: Float,
        baseHeight: Float
    ) -> SIMD3<Float> {

        let sampleDistance: Float = 0.1

        let left = surfaceHeight(
            atX: x - sampleDistance,
            z: z,
            baseHeight: baseHeight
        )

        let right = surfaceHeight(
            atX: x + sampleDistance,
            z: z,
            baseHeight: baseHeight
        )

        let back = surfaceHeight(
            atX: x,
            z: z - sampleDistance,
            baseHeight: baseHeight
        )

        let front = surfaceHeight(
            atX: x,
            z: z + sampleDistance,
            baseHeight: baseHeight
        )

        let normal = SIMD3<Float>(
            left - right,
            2 * sampleDistance,
            back - front
        )

        return simd_normalize(normal)
    }

    // MARK: - Water Color

    func color(depth: Float) -> SIMD3<Float> {

        let blend = min(
            max(depth / 4, 0),
            1
        )

        return settings.shallowColor
            + (settings.baseColor - settings.shallowColor)
            * blend
    }

    // MARK: - Settings

    func setWaveHeight(_ height: Float) {
        settings.waveHeight = min(
            max(height, 0),
            1
        )
    }

    func setWaveSpeed(_ speed: Float) {
        settings.waveSpeed = max(0, speed)
    }

    func setWaveFrequency(_ frequency: Float) {
        settings.waveFrequency = max(0.01, frequency)
    }

    func setOpacity(_ opacity: Float) {
        settings.opacity = min(
            max(opacity, 0),
            1
        )
    }

    func resetSettings() {
        settings = WaterSettings()
        elapsedTime = 0
    }
}
