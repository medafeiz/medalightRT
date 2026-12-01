
import Foundation
import simd

// MARK: - Fog Settings

struct FogSettings {

    var isEnabled = true

    var density: Float = 0.012

    var startDistance: Float = 20

    var endDistance: Float = 110

    var heightFalloff: Float = 0.025

    var color = SIMD3<Float>(
        0.65,
        0.75,
        0.85
    )
}

// MARK: - Fog System

final class FogSystem {

    private(set) var settings = FogSettings()

    // MARK: - Update

    func update(
        lighting: WorldLighting
    ) {

        // Fog colour follows the current sky colour.
        settings.color = lighting.skyColor
    }

    // MARK: - Distance Fog

    func distanceFactor(
        distance: Float
    ) -> Float {

        guard settings.isEnabled else {
            return 0
        }

        let start = settings.startDistance
        let end = max(
            settings.endDistance,
            start + 0.001
        )

        let normalizedDistance =
            (distance - start) / (end - start)

        let linearFactor = min(
            max(normalizedDistance, 0),
            1
        )

        // Exponential fog approximation.
        let exponentialFactor =
            1 - exp(
                -settings.density
                * distance
                * distance
            )

        return max(
            linearFactor,
            exponentialFactor
        )
    }

    // MARK: - Height Fog

    func heightFactor(
        worldHeight: Float,
        fogHeight: Float
    ) -> Float {

        guard settings.isEnabled else {
            return 0
        }

        let heightDifference = max(
            0,
            worldHeight - fogHeight
        )

        return exp(
            -heightDifference
            * settings.heightFalloff
        )
    }

    // MARK: - Combined Fog

    func fogFactor(
        distance: Float,
        worldHeight: Float,
        fogHeight: Float
    ) -> Float {

        let distanceFog = distanceFactor(
            distance: distance
        )

        let heightFog = heightFactor(
            worldHeight: worldHeight,
            fogHeight: fogHeight
        )

        return min(
            max(distanceFog * heightFog, 0),
            1
        )
    }

    // MARK: - Apply Fog

    func apply(
        surfaceColor: SIMD3<Float>,
        distance: Float,
        worldHeight: Float,
        fogHeight: Float
    ) -> SIMD3<Float> {

        let factor = fogFactor(
            distance: distance,
            worldHeight: worldHeight,
            fogHeight: fogHeight
        )

        return surfaceColor
            + (settings.color - surfaceColor) * factor
    }

    // MARK: - Settings

    func setEnabled(_ enabled: Bool) {
        settings.isEnabled = enabled
    }

    func setDensity(_ density: Float) {
        settings.density = max(0, density)
    }

    func setStartDistance(_ distance: Float) {
        settings.startDistance = max(0, distance)
    }

    func setEndDistance(_ distance: Float) {
        settings.endDistance = max(
            settings.startDistance + 1,
            distance
        )
    }

    func setHeightFalloff(_ falloff: Float) {
        settings.heightFalloff = max(0, falloff)
    }

    func setColor(_ color: SIMD3<Float>) {
        settings.color = color
    }

    func resetSettings() {
        settings = FogSettings()
    }
}
