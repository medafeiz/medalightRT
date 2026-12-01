
import Foundation
import simd

struct WorldLighting {

    // MARK: - Time

    var timeOfDay: Float = 0.25

    var dayDuration: Float = 1200

    var isDayNightCycleEnabled: Bool = true

    // MARK: - Lighting Settings

    var ambientStrength: Float = 0.25
    var sunlightStrength: Float = 1.0

    // MARK: - Update

    mutating func update(deltaTime: Float) {

        guard isDayNightCycleEnabled else {
            return
        }

        guard dayDuration > 0 else {
            return
        }

        timeOfDay += deltaTime / dayDuration

        if timeOfDay >= 1 {
            timeOfDay -= floor(timeOfDay)
        }
    }

    // MARK: - Sun Direction

    var sunDirection: SIMD3<Float> {

        let angle = timeOfDay * 2 * Float.pi

        let elevation = sin(angle)
        let horizontal = cos(angle)

        return simd_normalize(
            SIMD3<Float>(
                horizontal,
                elevation,
                0.35
            )
        )
    }

    // MARK: - Sunlight Intensity

    var currentSunlight: Float {

        let elevation = sin(timeOfDay * 2 * Float.pi)

        let daylight = max(0, elevation)

        return sunlightStrength * daylight
    }

    // MARK: - Ambient Light

    var currentAmbient: Float {

        let elevation = sin(timeOfDay * 2 * Float.pi)

        let daylight = max(0, elevation)

        let nightAmbient: Float = 0.12

        return nightAmbient
            + (ambientStrength - nightAmbient) * daylight
    }

    // MARK: - Sky Colour

    var skyColor: SIMD3<Float> {

        let elevation = sin(timeOfDay * 2 * Float.pi)

        let daylight = max(0, elevation)

        let dayColor = SIMD3<Float>(
            0.35,
            0.65,
            0.95
        )

        let nightColor = SIMD3<Float>(
            0.015,
            0.025,
            0.09
        )

        let sunsetColor = SIMD3<Float>(
            0.95,
            0.32,
            0.12
        )

        let horizonFactor = max(
            0,
            1 - abs(elevation) * 4
        )

        let baseColor = mix(
            nightColor,
            dayColor,
            daylight
        )

        return mix(
            baseColor,
            sunsetColor,
            horizonFactor * 0.45
        )
    }

    // MARK: - Helpers

    private func mix(
        _ a: SIMD3<Float>,
        _ b: SIMD3<Float>,
        _ t: Float
    ) -> SIMD3<Float> {

        a + (b - a) * min(max(t, 0), 1)
    }
}
