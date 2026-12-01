
import Foundation
import simd

// MARK: - World Mesher

/// Converts voxel blocks into visible triangle geometry.
/// Hidden faces between solid blocks are not generated.
enum WorldMesher {

    private struct Face {
        let corners: [SIMD3<Float>]
        let normal: SIMD3<Float>
        let shade: Float
    }

    // MARK: Build Chunk Mesh

    static func buildChunk(
        at coordinate: ChunkCoordinate,
        using world: WorldManager
    ) -> [VoxelVertex] {

        let chunk = world.ensureChunk(at: coordinate)

        var vertices: [VoxelVertex] = []
        vertices.reserveCapacity(16 * 16 * 6 * 6)

        let originX = coordinate.x * VoxelChunk.width
        let originZ = coordinate.z * VoxelChunk.depth

        for x in 0..<VoxelChunk.width {
            for y in 0..<VoxelChunk.height {
                for z in 0..<VoxelChunk.depth {

                    let block = chunk.block(
                        x: x,
                        y: y,
                        z: z
                    )

                    guard block != .air else {
                        continue
                    }

                    let worldX = originX + x
                    let worldZ = originZ + z

                    let blockPosition = SIMD3<Float>(
                        Float(worldX),
                        Float(y),
                        Float(worldZ)
                    )

                    let color = colorForBlock(block)

                    let faces = makeFaces(
                        at: blockPosition
                    )

                    for face in faces {

                        let neighbor = world.block(
                            atX: worldX + Int(face.normal.x),
                            y: y + Int(face.normal.y),
                            z: worldZ + Int(face.normal.z)
                        )

                        guard shouldRenderFace(
                            block: block,
                            neighbor: neighbor
                        ) else {
                            continue
                        }

                        let faceColor = color * face.shade

                        appendFace(
                            face,
                            color: faceColor,
                            to: &vertices
                        )
                    }
                }
            }
        }

        return vertices
    }

    // MARK: Face Visibility

    private static func shouldRenderFace(
        block: BlockType,
        neighbor: BlockType
    ) -> Bool {

        if neighbor == .air {
            return true
        }

        // Water is treated as a non-occluding block
        // for neighboring solid block surfaces.
        if neighbor == .water && block != .water {
            return true
        }

        return false
    }

    // MARK: Block Colors

    private static func colorForBlock(
        _ block: BlockType
    ) -> SIMD3<Float> {

        switch block {

        case .air:
            return SIMD3<Float>(0, 0, 0)

        case .grass:
            return SIMD3<Float>(0.30, 0.68, 0.22)

        case .dirt:
            return SIMD3<Float>(0.43, 0.29, 0.16)

        case .stone:
            return SIMD3<Float>(0.48, 0.49, 0.51)

        case .sand:
            return SIMD3<Float>(0.82, 0.75, 0.52)

        case .wood:
            return SIMD3<Float>(0.48, 0.29, 0.13)

        case .leaves:
            return SIMD3<Float>(0.18, 0.48, 0.17)

        case .water:
            return SIMD3<Float>(0.12, 0.38, 0.78)
        }
    }

    // MARK: Cube Faces

    private static func makeFaces(
        at position: SIMD3<Float>
    ) -> [Face] {

        let x0 = position.x
        let x1 = position.x + 1

        let y0 = position.y
        let y1 = position.y + 1

        let z0 = position.z
        let z1 = position.z + 1

        return [

            // Top
            Face(
                corners: [
                    SIMD3<Float>(x0, y1, z0),
                    SIMD3<Float>(x1, y1, z0),
                    SIMD3<Float>(x1, y1, z1),
                    SIMD3<Float>(x0, y1, z1)
                ],
                normal: SIMD3<Float>(0, 1, 0),
                shade: 1.0
            ),

            // Bottom
            Face(
                corners: [
                    SIMD3<Float>(x0, y0, z1),
                    SIMD3<Float>(x1, y0, z1),
                    SIMD3<Float>(x1, y0, z0),
                    SIMD3<Float>(x0, y0, z0)
                ],
                normal: SIMD3<Float>(0, -1, 0),
                shade: 0.45
            ),

            // Front
            Face(
                corners: [
                    SIMD3<Float>(x0, y0, z1),
                    SIMD3<Float>(x1, y0, z1),
                    SIMD3<Float>(x1, y1, z1),
                    SIMD3<Float>(x0, y1, z1)
                ],
                normal: SIMD3<Float>(0, 0, 1),
                shade: 0.80
            ),

            // Back
            Face(
                corners: [
                    SIMD3<Float>(x1, y0, z0),
                    SIMD3<Float>(x0, y0, z0),
                    SIMD3<Float>(x0, y1, z0),
                    SIMD3<Float>(x1, y1, z0)
                ],
                normal: SIMD3<Float>(0, 0, -1),
                shade: 0.65
            ),

            // Right
            Face(
                corners: [
                    SIMD3<Float>(x1, y0, z1),
                    SIMD3<Float>(x1, y0, z0),
                    SIMD3<Float>(x1, y1, z0),
                    SIMD3<Float>(x1, y1, z1)
                ],
                normal: SIMD3<Float>(1, 0, 0),
                shade: 0.70
            ),

            // Left
            Face(
                corners: [
                    SIMD3<Float>(x0, y0, z0),
                    SIMD3<Float>(x0, y0, z1),
                    SIMD3<Float>(x0, y1, z1),
                    SIMD3<Float>(x0, y1, z0)
                ],
                normal: SIMD3<Float>(-1, 0, 0),
                shade: 0.75
            )
        ]
    }

    // MARK: Append Triangles

    private static func appendFace(
        _ face: Face,
        color: SIMD3<Float>,
        to vertices: inout [VoxelVertex]
    ) {

        let indices = [0, 1, 2, 0, 2, 3]

        for index in indices {

            vertices.append(
                VoxelVertex(
                    position: face.corners[index],
                    normal: face.normal,
                    color: color
                )
            )
        }
    }
}
