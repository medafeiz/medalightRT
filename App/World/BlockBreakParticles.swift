
import Foundation

final class BlockBreakParticles {

    private let particleSystem: ParticleSystem

    var particlesPerBlock: Int = 18
    var dustParticlesPerBlock: Int = 6

    var isEnabled = true

    init(particleSystem: ParticleSystem) {
        self.particleSystem = particleSystem
    }

    func emit(
        at coordinate: BlockCoordinate,
        blockType: BlockType
    ) {
        guard isEnabled else {
            return
        }

        guard blockType != .air else {
            return
        }

        let center = SIMD3<Float>(
            Float(coordinate.x) + 0.5,
            Float(coordinate.y) + 0.5,
            Float(coordinate.z) + 0.5
        )

        let blockColor = color(for: blockType)

        particleSystem.emitBlockDebris(
            at: center,
            color: blockColor,
            count: particlesPerBlock
        )

        particleSystem.emitDust(
            at: center,
            count: dustParticlesPerBlock
        )
    }

    private func color(for block: BlockType) -> SIMD4<Float> {
        switch block {
        case .air:
            return SIMD4(0, 0, 0, 0)

        case .grass:
            return SIMD4(0.35, 0.65, 0.22, 1)

        case .dirt:
            return SIMD4(0.45, 0.28, 0.15, 1)

        case .stone:
            return SIMD4(0.55, 0.55, 0.55, 1)

        case .sand:
            return SIMD4(0.85, 0.76, 0.48, 1)

        case .wood:
            return SIMD4(0.48, 0.29, 0.13, 1)

        case .leaves:
            return SIMD4(0.25, 0.55, 0.18, 1)

        case .water:
            return SIMD4(0.2, 0.55, 0.9, 0.8)
        }
    }
}
