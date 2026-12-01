
import Foundation
import simd

// MARK: - Block Interaction

final class BlockInteraction {

    private let world: WorldManager
    private let player: PlayerController

    private(set) var selectedBlock: BlockType = .grass
    private(set) var lastHit: BlockRaycastHit?

    var reachDistance: Float = 6.0

    init(
        world: WorldManager,
        player: PlayerController
    ) {
        self.world = world
        self.player = player
    }

    // MARK: Select Block

    func selectBlock(_ block: BlockType) {
        guard block != .air else {
            return
        }

        selectedBlock = block
    }

    // MARK: Find Target

    @discardableResult
    func updateTarget() -> BlockRaycastHit? {

        let state = player.state

        let hit = WorldRaycaster.cast(
            origin: state.position,
            direction: state.forwardDirection,
            maxDistance: reachDistance,
            world: world
        )

        lastHit = hit

        return hit
    }

    // MARK: Break Block

    @discardableResult
    func breakBlock() -> Bool {

        guard let hit = updateTarget() else {
            return false
        }

        guard hit.block != .air else {
            return false
        }

        return world.setBlock(
            .air,
            atX: hit.blockPosition.x,
            y: hit.blockPosition.y,
            z: hit.blockPosition.z
        )
    }

    // MARK: Place Block

    @discardableResult
    func placeBlock() -> Bool {

        guard let hit = updateTarget() else {
            return false
        }

        let target = hit.adjacentPosition

        // Do not replace existing blocks.
        guard world.block(
            atX: target.x,
            y: target.y,
            z: target.z
        ) == .air else {
            return false
        }

        // Prevent placing a block inside the player.
        guard !overlapsPlayer(at: target) else {
            return false
        }

        return world.setBlock(
            selectedBlock,
            atX: target.x,
            y: target.y,
            z: target.z
        )
    }

    // MARK: Player Collision Check

    private func overlapsPlayer(
        at coordinate: BlockCoordinate
    ) -> Bool {

        let position = player.state.position

        let blockMinX = Float(coordinate.x)
        let blockMaxX = blockMinX + 1

        let blockMinY = Float(coordinate.y)
        let blockMaxY = blockMinY + 1

        let blockMinZ = Float(coordinate.z)
        let blockMaxZ = blockMinZ + 1

        // Approximate player body around the camera position.
        let playerRadius: Float = 0.3
        let playerBottom = position.y - 1.6
        let playerTop = position.y + 0.2

        let overlapsX =
            position.x + playerRadius > blockMinX
            && position.x - playerRadius < blockMaxX

        let overlapsY =
            playerTop > blockMinY
            && playerBottom < blockMaxY

        let overlapsZ =
            position.z + playerRadius > blockMinZ
            && position.z - playerRadius < blockMaxZ

        return overlapsX && overlapsY && overlapsZ
    }

    // MARK: Clear Target

    func clearTarget() {
        lastHit = nil
    }
}
