
import Foundation
import simd

// MARK: - Block Coordinate

struct BlockCoordinate: Hashable {

    let x: Int
    let y: Int
    let z: Int

    var position: SIMD3<Int> {
        SIMD3<Int>(x, y, z)
    }
}

// MARK: - Raycast Hit

struct BlockRaycastHit {

    /// Coordinates of the block that was hit.
    let blockPosition: BlockCoordinate

    /// Coordinates of the adjacent block.
    /// Useful when placing a new block.
    let adjacentPosition: BlockCoordinate

    /// Surface direction that was hit.
    let faceNormal: SIMD3<Int>

    let block: BlockType
    let distance: Float
}

// MARK: - World Raycaster

enum WorldRaycaster {

    /// Casts a ray through the voxel world.
    ///
    /// - Parameters:
    ///   - origin: Camera position in world coordinates.
    ///   - direction: Normalized camera direction.
    ///   - maxDistance: Maximum ray length.
    ///   - world: Active world manager.
    ///
    /// - Returns: The first block hit, or nil.
    static func cast(
        origin: SIMD3<Float>,
        direction: SIMD3<Float>,
        maxDistance: Float,
        world: WorldManager
    ) -> BlockRaycastHit? {

        guard maxDistance > 0 else {
            return nil
        }

        let directionLength = simd_length(direction)

        guard directionLength > 0.00001 else {
            return nil
        }

        let rayDirection = direction / directionLength

        // Starting voxel.
        var cell = SIMD3<Int>(
            Int(floor(origin.x)),
            Int(floor(origin.y)),
            Int(floor(origin.z))
        )

        let stepX = rayDirection.x > 0 ? 1 : -1
        let stepY = rayDirection.y > 0 ? 1 : -1
        let stepZ = rayDirection.z > 0 ? 1 : -1

        let deltaX = rayDirection.x == 0
            ? Float.infinity
            : abs(1 / rayDirection.x)

        let deltaY = rayDirection.y == 0
            ? Float.infinity
            : abs(1 / rayDirection.y)

        let deltaZ = rayDirection.z == 0
            ? Float.infinity
            : abs(1 / rayDirection.z)

        var maxX: Float
        var maxY: Float
        var maxZ: Float

        if rayDirection.x > 0 {
            maxX = (Float(cell.x + 1) - origin.x)
                / rayDirection.x
        } else if rayDirection.x < 0 {
            maxX = (origin.x - Float(cell.x))
                / -rayDirection.x
        } else {
            maxX = .infinity
        }

        if rayDirection.y > 0 {
            maxY = (Float(cell.y + 1) - origin.y)
                / rayDirection.y
        } else if rayDirection.y < 0 {
            maxY = (origin.y - Float(cell.y))
                / -rayDirection.y
        } else {
            maxY = .infinity
        }

        if rayDirection.z > 0 {
            maxZ = (Float(cell.z + 1) - origin.z)
                / rayDirection.z
        } else if rayDirection.z < 0 {
            maxZ = (origin.z - Float(cell.z))
                / -rayDirection.z
        } else {
            maxZ = .infinity
        }

        var distance: Float = 0

        var normal = SIMD3<Int>(0, 0, 0)

        // Check the starting voxel.
        let startingBlock = world.block(
            atX: cell.x,
            y: cell.y,
            z: cell.z
        )

        if startingBlock != .air {
            return makeHit(
                cell: cell,
                normal: normal,
                block: startingBlock,
                distance: 0
            )
        }

        // Traverse voxels until the ray reaches its limit.
        while distance <= maxDistance {

            if maxX < maxY && maxX < maxZ {

                distance = maxX
                maxX += deltaX

                cell.x += stepX

                normal = SIMD3<Int>(
                    -stepX,
                    0,
                    0
                )

            } else if maxY < maxZ {

                distance = maxY
                maxY += deltaY

                cell.y += stepY

                normal = SIMD3<Int>(
                    0,
                    -stepY,
                    0
                )

            } else {

                distance = maxZ
                maxZ += deltaZ

                cell.z += stepZ

                normal = SIMD3<Int>(
                    0,
                    0,
                    -stepZ
                )
            }

            if distance > maxDistance {
                break
            }

            let block = world.block(
                atX: cell.x,
                y: cell.y,
                z: cell.z
            )

            if block != .air {

                return makeHit(
                    cell: cell,
                    normal: normal,
                    block: block,
                    distance: distance
                )
            }
        }

        return nil
    }

    // MARK: Hit Construction

    private static func makeHit(
        cell: SIMD3<Int>,
        normal: SIMD3<Int>,
        block: BlockType,
        distance: Float
    ) -> BlockRaycastHit {

        let blockPosition = BlockCoordinate(
            x: cell.x,
            y: cell.y,
            z: cell.z
        )

        let adjacentPosition = BlockCoordinate(
            x: cell.x + normal.x,
            y: cell.y + normal.y,
            z: cell.z + normal.z
        )

        return BlockRaycastHit(
            blockPosition: blockPosition,
            adjacentPosition: adjacentPosition,
            faceNormal: normal,
            block: block,
            distance: distance
        )
    }
}
