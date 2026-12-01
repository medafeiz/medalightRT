
import Foundation

final class ChunkMeshManager {

    private let world: WorldManager

    private var meshes: [ChunkCoordinate: [VoxelVertex]] = [:]
    private var dirtyChunks: Set<ChunkCoordinate> = []

    init(world: WorldManager) {
        self.world = world
    }

    // MARK: - Mesh Access

    func mesh(for coordinate: ChunkCoordinate) -> [VoxelVertex] {

        if dirtyChunks.contains(coordinate) ||
            meshes[coordinate] == nil {

            rebuildChunk(at: coordinate)
        }

        return meshes[coordinate] ?? []
    }

    // MARK: - Rebuild

    func rebuildChunk(at coordinate: ChunkCoordinate) {

        let vertices = WorldMesher.buildChunk(
            at: coordinate,
            using: world
        )

        meshes[coordinate] = vertices
        dirtyChunks.remove(coordinate)
    }

    // MARK: - Invalidate

    func invalidateChunk(at coordinate: ChunkCoordinate) {
        dirtyChunks.insert(coordinate)
    }

    func invalidateAll() {
        for coordinate in meshes.keys {
            dirtyChunks.insert(coordinate)
        }
    }

    // MARK: - Block Changes

    func blockChanged(
        atX x: Int,
        y: Int,
        z: Int
    ) {

        let chunkX = Self.floorDivision(x, by: VoxelChunk.width)
        let chunkZ = Self.floorDivision(z, by: VoxelChunk.depth)

        let localX = x - chunkX * VoxelChunk.width
        let localZ = z - chunkZ * VoxelChunk.depth

        let coordinate = ChunkCoordinate(
            x: chunkX,
            z: chunkZ
        )

        invalidateChunk(at: coordinate)

        // A block on a chunk boundary can affect its neighbour's mesh.
        if localX == 0 {
            invalidateChunk(
                at: ChunkCoordinate(x: chunkX - 1, z: chunkZ)
            )
        }

        if localX == VoxelChunk.width - 1 {
            invalidateChunk(
                at: ChunkCoordinate(x: chunkX + 1, z: chunkZ)
            )
        }

        if localZ == 0 {
            invalidateChunk(
                at: ChunkCoordinate(x: chunkX, z: chunkZ - 1)
            )
        }

        if localZ == VoxelChunk.depth - 1 {
            invalidateChunk(
                at: ChunkCoordinate(x: chunkX, z: chunkZ + 1)
            )
        }
    }

    // MARK: - Utilities

    func removeAllMeshes() {
        meshes.removeAll()
        dirtyChunks.removeAll()
    }

    var cachedChunkCount: Int {
        meshes.count
    }

    var pendingRebuildCount: Int {
        dirtyChunks.count
    }

    private static func floorDivision(
        _ value: Int,
        by divisor: Int
    ) -> Int {
        let quotient = value / divisor
        let remainder = value % divisor

        if remainder != 0 && value < 0 {
            return quotient - 1
        }

        return quotient
    }
}
