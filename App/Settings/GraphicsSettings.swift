
import Foundation

// MARK: - Graphics Preset

enum GraphicsPreset: String, CaseIterable, Codable {
    case potato
    case low
    case medium
    case high
    case ultra
    case custom
}

// MARK: - Graphics Settings

struct GraphicsSettings: Codable {

    // MARK: Display

    var renderDistance: Int = 2

    var targetFPS: Int = 60

    var resolutionScale: Float = 1.0

    // MARK: Rendering Features

    var shadowsEnabled = true
    var ambientOcclusionEnabled = true
    var reflectionsEnabled = true
    var fogEnabled = true
    var cloudsEnabled = true
    var waterAnimationEnabled = true
    var dayNightCycleEnabled = true

    // MARK: Quality

    var shadowQuality: ShadowQuality = .medium
    var aoQuality: AOQuality = .medium
    var reflectionQuality: ReflectionQuality = .medium

    // MARK: Advanced

    var anisotropicFiltering = true
    var antiAliasing = true
    var bloomEnabled = false
    var motionBlurEnabled = false

    // MARK: Preset

    var preset: GraphicsPreset = .medium

    // MARK: Apply Preset

    mutating func apply(_ preset: GraphicsPreset) {

        self.preset = preset

        switch preset {

        case .potato:

            renderDistance = 1
            targetFPS = 30
            resolutionScale = 0.5

            shadowsEnabled = false
            ambientOcclusionEnabled = false
            reflectionsEnabled = false
            fogEnabled = true
            cloudsEnabled = false
            waterAnimationEnabled = false

            shadowQuality = .low
            aoQuality = .low
            reflectionQuality = .low

            antiAliasing = false
            anisotropicFiltering = false

        case .low:

            renderDistance = 2
            targetFPS = 60
            resolutionScale = 0.65

            shadowsEnabled = true
            ambientOcclusionEnabled = false
            reflectionsEnabled = false
            fogEnabled = true
            cloudsEnabled = true
            waterAnimationEnabled = true

            shadowQuality = .low
            aoQuality = .low
            reflectionQuality = .low

            antiAliasing = true
            anisotropicFiltering = false

        case .medium:

            renderDistance = 3
            targetFPS = 60
            resolutionScale = 0.8

            shadowsEnabled = true
            ambientOcclusionEnabled = true
            reflectionsEnabled = true
            fogEnabled = true
            cloudsEnabled = true
            waterAnimationEnabled = true

            shadowQuality = .medium
            aoQuality = .medium
            reflectionQuality = .medium

            antiAliasing = true
            anisotropicFiltering = true

        case .high:

            renderDistance = 5
            targetFPS = 60
            resolutionScale = 1.0

            shadowsEnabled = true
            ambientOcclusionEnabled = true
            reflectionsEnabled = true
            fogEnabled = true
            cloudsEnabled = true
            waterAnimationEnabled = true

            shadowQuality = .high
            aoQuality = .high
            reflectionQuality = .high

            antiAliasing = true
            anisotropicFiltering = true

        case .ultra:

            renderDistance = 8
            targetFPS = 120
            resolutionScale = 1.0

            shadowsEnabled = true
            ambientOcclusionEnabled = true
            reflectionsEnabled = true
            fogEnabled = true
            cloudsEnabled = true
            waterAnimationEnabled = true

            shadowQuality = .ultra
            aoQuality = .ultra
            reflectionQuality = .ultra

            antiAliasing = true
            anisotropicFiltering = true

        case .custom:
            break
        }
    }

    // MARK: Reset

    static var `default`: GraphicsSettings {
        GraphicsSettings()
    }
}
