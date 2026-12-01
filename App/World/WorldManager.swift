
import Foundation

// MARK: - World Manager

/// Owns the active world and manages its voxel chunks.
final class WorldManager {

    private(set) var world: SavedWorld

    private var chunks: [ChunkCoordinate: VoxelChunk]

    private let store: WorldStore

    // MARK: Initialization

    init(
        world: SavedWorld,
        store: WorldStore
    ) {
        self.world = world
        self.store = store

        var loadedChunks: [ChunkCoordinate: VoxelChunk] = [:]

        for chunk in world.chunks {
            loadedChunks[chunk.coordinate] = chunk
        }

        self.chunks = loadedChunks
    }

    // MARK: Create World

    static func create(
        name: String,
        seed: UInt64? = nil,
        store: WorldStore
    ) throws -> WorldManager {

        let trimmedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedName.isEmpty else {
            throw WorldManagerError.invalidWorldName
        }

        let world = SavedWorld(
            name: trimmedName,
            seed: seed ?? UInt64.random(
                in: 1...UInt64.max
            )
        )

        return WorldManager(
            world: world,
            store: store
        )
    }

    // MARK: Load World

    static func load(
        id: UUID,
        store: WorldStore
    ) throws -> WorldManager {

        let world = try store.load(id: id)

        return WorldManager(
            world: world,
            store: store
        )
    }

    // MARK: Chunk Access

    /// Returns an existing chunk or generates it when missing.
    @discardableResult
    func ensureChunk(
        at coordinate: ChunkCoordinate
    ) -> VoxelChunk {

        if let existing = chunks[coordinate] {
            return existing
        }

        let generated = WorldGenerator.makeChunk(
            at: coordinate,
            seed: world.seed
        )

        chunks[coordinate] = generated

        return generated
    }

    func chunk(
        at coordinate: ChunkCoordinate
    ) -> VoxelChunk? {

        return chunks[coordinate]
    }

    var loadedChunkCount: Int {
        chunks.count
    }

    // MARK: Block Reading

    /// Reads a block using absolute world coordinates.
    func block(
        atX x: Int,
        y: Int,
        z: Int
    ) -> BlockType {

        guard (0..<VoxelChunk.height).contains(y) else {
            return .air
        }

        let chunkX = Self.floorDivision(
            x,
            by: VoxelChunk.width
        )

        let chunkZ = Self.floorDivision(
            z,
            by: VoxelChunk.depth
        )

        let localX = x - chunkX * VoxelChunk.width
        let localZ = z - chunkZ * VoxelChunk.depth

        let coordinate = ChunkCoordinate(
            x: chunkX,
            z: chunkZ
        )

        let targetChunk = ensureChunk(at: coordinate)

        return targetChunk.block(
            x: localX,
            y: y,
            z: localZ
        )
    }

    // MARK: Block Editing

    /// Changes a block using absolute world coordinates.
    /// Returns false when the requested Y coordinate is outside the world.
    @discardableResult
    func setBlock(
        _ block: BlockType,
        atX x: Int,
        y: Int,
        z: Int
    ) -> Bool {

        guard (0..<VoxelChunk.height).contains(y) else {
            return false
        }

        let chunkX = Self.floorDivision(
            x,
            by: VoxelChunk.width
        )

        let chunkZ = Self.floorDivision(
            z,
            by: VoxelChunk.depth
        )

        let localX = x - chunkX * VoxelChunk.width
        let localZ = z - chunkZ * VoxelChunk.depth

        let coordinate = ChunkCoordinate(
            x: chunkX,
            z: chunkZ
        )

        var targetChunk = ensureChunk(at: coordinate)

        targetChunk.setBlock(
            block,
            x: localX,
            y: y,
            z: localZ
        )

        chunks[coordinate] = targetChunk

        return true
    }

    // MARK: Save World

    func save() throws {

        world.chunks = chunks.values.sorted {
            if $0.coordinate.x != $1.coordinate.x {
                return $0.coordinate.x < $1.coordinate.x
            }

            return $0.coordinate.z < $1.coordinate.z
        }

        world.updatedAt = Date()

        try store.save(world)
    }

    // MARK: Delete World

    func delete() throws {
        try store.delete(id: world.id)
    }

    // MARK: Coordinate Helpers

    /// Swift integer division truncates toward zero.
    /// This helper ensures correct chunk coordinates for negative positions.
    private static func floorDivision(
        _ value: Int,
        by divisor: Int
    ) -> Int {

        let quotient = value / divisor
        let remainder = value % divisor

        if remainder < 0 {
            return quotient - 1
        }

        return quotient
    }
}

// MARK: - World Manager Errors

enum WorldManagerError: Error {
    case invalidWorldName
}
