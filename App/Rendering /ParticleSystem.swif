
import Foundation
import simd

// MARK: - Particle Type

enum ParticleType {
    case blockDebris
    case dust
    case waterSplash
    case leaf
    case rain
}

// MARK: - Particle

struct GameParticle {

    var position: SIMD3<Float>
    var velocity: SIMD3<Float>

    var color: SIMD4<Float>

    var size: Float
    var lifetime: Float
    var maximumLifetime: Float

    var type: ParticleType

    var alpha: Float {
        guard maximumLifetime > 0 else {
            return 0
        }

        return max(
            lifetime / maximumLifetime,
            0
        )
    }
}

// MARK: - Particle Settings

struct ParticleSystemSettings {

    var enabled = true

    var maximumParticles = 2000

    var gravity: Float = 9.8

    var globalLifetimeMultiplier: Float = 1

    var blockDebrisCount = 12

    var waterSplashCount = 16

    var dustCount = 8
}

// MARK: - Particle System

final class ParticleSystem {

    private(set) var particles: [GameParticle] = []

    var settings = ParticleSystemSettings()

    // MARK: Update

    func update(deltaTime: Float) {

        guard settings.enabled, deltaTime > 0 else {
            return
        }

        for index in particles.indices {

            particles[index].lifetime -= deltaTime

            particles[index].velocity.y -=
                settings.gravity * deltaTime

            particles[index].position +=
                particles[index].velocity * deltaTime
        }

        particles.removeAll {
            $0.lifetime <= 0
        }
    }

    // MARK: Block Debris

    func emitBlockDebris(
        at position: SIMD3<Float>,
        color: SIMD4<Float>
    ) {

        emit(
            count: settings.blockDebrisCount,
            at: position,
            color: color,
            type: .blockDebris,
            speed: 2.5,
            size: 0.12,
            lifetime: 0.8
        )
    }

    // MARK: Dust

    func emitDust(
        at position: SIMD3<Float>,
        color: SIMD4<Float> = SIMD4<Float>(
            0.65, 0.58, 0.45, 1
        )
    ) {

        emit(
            count: settings.dustCount,
            at: position,
            color: color,
            type: .dust,
            speed: 0.8,
            size: 0.08,
            lifetime: 1.2
        )
    }

    // MARK: Water Splash

    func emitWaterSplash(
        at position: SIMD3<Float>
    ) {

        emit(
            count: settings.waterSplashCount,
            at: position,
            color: SIMD4<Float>(
                0.25, 0.65, 1, 0.8
            ),
            type: .waterSplash,
            speed: 2,
            size: 0.07,
            lifetime: 0.7
        )
    }

    // MARK: Leaves

    func emitLeaves(
        at position: SIMD3<Float>
    ) {

        emit(
            count: 10,
            at: position,
            color: SIMD4<Float>(
                0.2, 0.65, 0.18, 1
            ),
            type: .leaf,
            speed: 1.2,
            size: 0.09,
            lifetime: 2
        )
    }

    // MARK: Rain

    func emitRain(
        around position: SIMD3<Float>,
        count: Int = 20
    ) {

        guard settings.enabled else {
            return
        }

        for _ in 0..<min(count, settings.maximumParticles) {

            let offset = SIMD3<Float>(
                Float.random(in: -8...8),
                Float.random(in: 4...12),
                Float.random(in: -8...8)
            )

            let particle = GameParticle(
                position: position + offset,
                velocity: SIMD3<Float>(
                    0,
                    -12,
                    0
                ),
                color: SIMD4<Float>(
                    0.65, 0.78, 1, 0.65
                ),
                size: 0.025,
                lifetime: 1.5,
                maximumLifetime: 1.5,
                type: .rain
            )

            addParticle(particle)
        }
    }

    // MARK: Generic Emit

    private func emit(
        count: Int,
        at position: SIMD3<Float>,
        color: SIMD4<Float>,
        type: ParticleType,
        speed: Float,
        size: Float,
        lifetime: Float
    ) {

        guard settings.enabled else {
            return
        }

        let safeCount = min(
            max(count, 0),
            settings.maximumParticles
        )

        for _ in 0..<safeCount {

            let direction = randomDirection()

            let velocity = direction * Float.random(
                in: speed * 0.35...speed
            )

            let adjustedLifetime =
                lifetime * settings.globalLifetimeMultiplier

            let particle = GameParticle(
                position: position,
                velocity: velocity,
                color: color,
                size: size,
                lifetime: adjustedLifetime,
                maximumLifetime: adjustedLifetime,
                type: type
            )

            addParticle(particle)
        }
    }

    // MARK: Add Particle

    private func addParticle(
        _ particle: GameParticle
    ) {

        guard settings.maximumParticles > 0 else {
            return
        }

        if particles.count >= settings.maximumParticles {
            particles.removeFirst()
        }

        particles.append(particle)
    }

    // MARK: Random Direction

    private func randomDirection() -> SIMD3<Float> {

        let x = Float.random(in: -1...1)
        let y = Float.random(in: 0...1)
        let z = Float.random(in: -1...1)

        let direction = SIMD3<Float>(x, y, z)

        let length = simd_length(direction)

        guard length > 0.001 else {
            return SIMD3<Float>(0, 1, 0)
        }

        return direction / length
    }

    // MARK: Management

    func clear() {
        particles.removeAll(keepingCapacity: true)
    }

    func setEnabled(_ enabled: Bool) {
        settings.enabled = enabled

        if !enabled {
            clear()
        }
    }

    var particleCount: Int {
        particles.count
    }
}
