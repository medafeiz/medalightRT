
import Foundation
import simd

// MARK: - Cloud Data

struct CloudCell: Identifiable {

    let id: Int

    var position: SIMD3<Float>

    var size: SIMD2<Float>

    var opacity: Float
}

// MARK: - Cloud System

final class CloudSystem {

    private(set) var clouds: [CloudCell] = []

    var cloudHeight: Float = 30
    var movementSpeed: Float = 0.8

    var worldSize: Float = 160

    private var animationOffset: Float = 0

    private let seed: UInt64

    init(seed: UInt64 = 12345) {
        self.seed = seed
        generateClouds()
    }

    // MARK: - Generate Clouds

    func generateClouds() {

        clouds.removeAll()

        var random = SeededRandomNumberGenerator(
            seed: seed
        )

        let cloudCount = 45

        for index in 0..<cloudCount {

            let x = random.nextFloat(
                min: -worldSize / 2,
                max: worldSize / 2
            )

            let z = random.nextFloat(
                min: -worldSize / 2,
                max: worldSize / 2
            )

            let width = random.nextFloat(
                min: 8,
                max: 20
            )

            let depth = random.nextFloat(
                min: 6,
                max: 15
            )

            let opacity = random.nextFloat(
                min: 0.65,
                max: 0.95
            )

            clouds.append(
                CloudCell(
                    id: index,
                    position: SIMD3<Float>(
                        x,
                        cloudHeight,
                        z
                    ),
                    size: SIMD2<Float>(
                        width,
                        depth
                    ),
                    opacity: opacity
                )
            )
        }
    }

    // MARK: - Update

    func update(deltaTime: Float) {

        guard deltaTime > 0 else {
            return
        }

        animationOffset += movementSpeed * deltaTime

        if animationOffset >= worldSize {
            animationOffset -= worldSize
        }
    }

    // MARK: - Cloud Positions

    func cloudPositions(
        relativeTo playerPosition: SIMD3<Float>
    ) -> [CloudCell] {

        let halfSize = worldSize / 2

        return clouds.map { cloud in

            var updatedCloud = cloud

            let relativeX =
                cloud.position.x - playerPosition.x
                + animationOffset

            let wrappedX =
                relativeX.truncatingRemainder(
                    dividingBy: worldSize
                )

            let normalizedX = wrappedX < -halfSize
                ? wrappedX + worldSize
                : (wrappedX > halfSize
                    ? wrappedX - worldSize
                    : wrappedX)

            updatedCloud.position = SIMD3<Float>(
                playerPosition.x + normalizedX,
                cloud.position.y,
                playerPosition.z
                    + cloud.position.z
                    - playerPosition.z
            )

            return updatedCloud
        }
    }

    // MARK: - Settings

    func setMovementSpeed(_ speed: Float) {
        movementSpeed = max(0, speed)
    }

    func setCloudHeight(_ height: Float) {
        cloudHeight = height

        for index in clouds.indices {
            clouds[index].position.y = height
        }
    }
}

// MARK: - Seeded Random Generator

private struct SeededRandomNumberGenerator:
    RandomNumberGenerator {

    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 1 : seed
    }

    mutating func next() -> UInt64 {

        state &+= 0x9E3779B97F4A7C15

        var value = state

        value = (value ^ (value >> 30))
            &* 0xBF58476D1CE4E5B9

        value = (value ^ (value >> 27))
            &* 0x94D049BB133111EB

        return value ^ (value >> 31)
    }

    mutating func nextFloat(
        min minimum: Float,
        max maximum: Float
    ) -> Float {

        let value = Float(
            next() >> 40
        ) / Float(1 << 24)

        return minimum + value * (maximum - minimum)
    }
}
