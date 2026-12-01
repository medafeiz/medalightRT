
import Foundation
import simd

final class ChunkStreamingManager {

    private let world: WorldManager
    private let meshManager: ChunkMeshManager

    // 2 means two chunks in every direction from the player.
    var renderDistance: Int = 2

    private let chunkSize = 16

    private var currentCenter: ChunkCoordinate?
    private(set) var activeChunks: Set<ChunkCoordinate> = []

    init(
        world: WorldManager,
        meshManager: ChunkMeshManager
    ) {
        self.world = world
        self.meshManager = meshManager
    }

    // MARK: - Update Streaming

    func update(playerPosition: SIMD3<Float>) {

        let center = ChunkCoordinate(
            x: worldCoordinateToChunk(playerPosition.x),
            z: worldCoordinateToChunk(playerPosition.z)
        )

        // Do nothing if the player remains in the same chunk.
        guard center != currentCenter else {
            return
        }

        currentCenter = center

        loadChunksAround(center)
    }

    // MARK: - Load Nearby Chunks

    private func loadChunksAround(
        _ center: ChunkCoordinate
    ) {

        var newActiveChunks = Set<ChunkCoordinate>()

        for x in -renderDistance...renderDistance {
            for z in -renderDistance...renderDistance {

                let coordinate = ChunkCoordinate(
                    x: center.x + x,
                    z: center.z + z
                )

                newActiveChunks.insert(coordinate)

                // Generate the chunk if it does not exist.
                world.ensureChunk(at: coordinate)
            }
        }

        activeChunks = newActiveChunks
    }

    // MARK: - Chunk Coordinates

    private func worldCoordinateToChunk(
        _ position: Float
    ) -> Int {

        Int(floor(position / Float(chunkSize)))
    }

    // MARK: - Manual Refresh

    func refresh() {
        currentCenter = nil
    }

    // MARK: - Information

    var activeChunkCount: Int {
        activeChunks.count
    }

    var centerChunk: ChunkCoordinate? {
        currentCenter
    }
}
