
import Foundation
import simd

// MARK: - Weather State

struct WeatherState {

    var type: WeatherType = .clear

    var rainIntensity: Float = 0

    var cloudCoverage: Float = 0.15

    var windStrength: Float = 0.2

    var lightningIntensity: Float = 0

    var fogMultiplier: Float = 1

    var isRaining: Bool {
        rainIntensity > 0.05
    }

    var isStorming: Bool {
        type == .storm
    }
}

// MARK: - Weather Settings

struct WeatherSystemSettings {

    var transitionDuration: Float = 15

    var automaticWeatherChanges = true

    var minimumWeatherDuration: Float = 120

    var maximumWeatherDuration: Float = 360

    var lightningEnabled = true
}

// MARK: - Weather System

final class WeatherSystem {

    private(set) var state = WeatherState()

    var settings = WeatherSystemSettings()

    private var targetRain: Float = 0
    private var targetClouds: Float = 0.15
    private var targetWind: Float = 0.2
    private var targetFog: Float = 1

    private var weatherTimer: Float = 0
    private var nextWeatherChange: Float = 240

    private var lightningTimer: Float = 0
    private var lightningCooldown: Float = 0

    // MARK: Update

    func update(deltaTime: Float) {

        guard deltaTime > 0 else {
            return
        }

        if settings.automaticWeatherChanges {
            updateWeatherTimer(deltaTime: deltaTime)
        }

        updateTransitions(deltaTime: deltaTime)

        if settings.lightningEnabled {
            updateLightning(deltaTime: deltaTime)
        }
    }

    // MARK: Weather Timer

    private func updateWeatherTimer(
        deltaTime: Float
    ) {

        weatherTimer += deltaTime

        guard weatherTimer >= nextWeatherChange else {
            return
        }

        weatherTimer = 0

        let minimum = settings.minimumWeatherDuration
        let maximum = max(
            minimum,
            settings.maximumWeatherDuration
        )

        nextWeatherChange = Float.random(
            in: minimum...maximum
        )

        let options: [WeatherType] = [
            .clear,
            .cloudy,
            .rain,
            .storm
        ]

        let next = options.randomElement() ?? .clear

        setWeather(next)
    }

    // MARK: Set Weather

    func setWeather(_ weather: WeatherType) {

        state.type = weather

        switch weather {

        case .clear:

            targetRain = 0
            targetClouds = 0.15
            targetWind = 0.2
            targetFog = 1

        case .cloudy:

            targetRain = 0
            targetClouds = 0.75
            targetWind = 0.35
            targetFog = 1.1

        case .rain:

            targetRain = 0.75
            targetClouds = 0.9
            targetWind = 0.65
            targetFog = 1.35

        case .storm:

            targetRain = 1
            targetClouds = 1
            targetWind = 1
            targetFog = 1.7
        }
    }

    // MARK: Transitions

    private func updateTransitions(
        deltaTime: Float
    ) {

        let duration = max(
            settings.transitionDuration,
            0.01
        )

        let factor = min(
            deltaTime / duration,
            1
        )

        state.rainIntensity = mix(
            state.rainIntensity,
            targetRain,
            factor
        )

        state.cloudCoverage = mix(
            state.cloudCoverage,
            targetClouds,
            factor
        )

        state.windStrength = mix(
            state.windStrength,
            targetWind,
            factor
        )

        state.fogMultiplier = mix(
            state.fogMultiplier,
            targetFog,
            factor
        )
    }

    // MARK: Lightning

    private func updateLightning(
        deltaTime: Float
    ) {

        lightningCooldown = max(
            0,
            lightningCooldown - deltaTime
        )

        if lightningTimer > 0 {

            lightningTimer -= deltaTime

            state.lightningIntensity = min(
                lightningTimer * 8,
                1
            )

            return
        }

        state.lightningIntensity = 0

        guard
            state.type == .storm,
            lightningCooldown <= 0
        else {
            return
        }

        if Float.random(in: 0...1) < deltaTime * 0.08 {

            lightningTimer = 0.15
            lightningCooldown = Float.random(
                in: 3...10
            )
        }
    }

    // MARK: Manual Controls

    func setAutomaticWeatherChanges(
        _ enabled: Bool
    ) {
        settings.automaticWeatherChanges = enabled
    }

    func reset() {

        state = WeatherState()

        targetRain = 0
        targetClouds = 0.15
        targetWind = 0.2
        targetFog = 1

        weatherTimer = 0
        nextWeatherChange = 240

        lightningTimer = 0
        lightningCooldown = 0
    }

    // MARK: Helpers

    private func mix(
        _ a: Float,
        _ b: Float,
        _ t: Float
    ) -> Float {

        a + (b - a) * t
    }
}
