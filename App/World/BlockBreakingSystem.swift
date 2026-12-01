
import Foundation
import Combine

final class BlockBreakingSystem: ObservableObject {

    @Published private(set) var isBreaking = false
    @Published private(set) var progress: Float = 0
    @Published private(set) var targetBlock: BlockCoordinate?

    private var elapsedTime: Float = 0
    private var requiredTime: Float = 0

    private let interaction: BlockInteraction

    var onBlockBroken: ((BlockCoordinate, BlockType) -> Void)?

    init(interaction: BlockInteraction) {
        self.interaction = interaction
    }

    func startBreaking(
        coordinate: BlockCoordinate,
        blockType: BlockType
    ) {
        guard blockType != .air else {
            cancelBreaking()
            return
        }

        if targetBlock != coordinate {
            elapsedTime = 0
            progress = 0
        }

        targetBlock = coordinate
        requiredTime = miningTime(for: blockType)
        isBreaking = true
    }

    func update(deltaTime: Float) {
        guard isBreaking else {
            return
        }

        guard deltaTime > 0 else {
            return
        }

        elapsedTime += min(deltaTime, 0.1)

        if requiredTime <= 0 {
            progress = 1
        } else {
            progress = min(elapsedTime / requiredTime, 1)
        }

        if progress >= 1 {
            finishBreaking()
        }
    }

    func cancelBreaking() {
        isBreaking = false
        progress = 0
        elapsedTime = 0
        requiredTime = 0
        targetBlock = nil
    }

    private func finishBreaking() {
        guard let coordinate = targetBlock else {
            cancelBreaking()
            return
        }

        let brokenBlock = interaction.world.block(
            at: coordinate
        )

        guard brokenBlock != .air else {
            cancelBreaking()
            return
        }

        let success = interaction.breakBlock(
            at: coordinate
        )

        if success {
            onBlockBroken?(coordinate, brokenBlock)
        }

        cancelBreaking()
    }

    private func miningTime(for block: BlockType) -> Float {
        switch block {
        case .air:
            return 0

        case .grass:
            return 0.35

        case .dirt:
            return 0.35

        case .sand:
            return 0.35

        case .wood:
            return 0.9

        case .leaves:
            return 0.2

        case .stone:
            return 1.5

        case .water:
            return 0.1
        }
    }
}
