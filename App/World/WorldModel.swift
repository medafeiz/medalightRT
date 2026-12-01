
import Foundation

// MARK: - Block Types

/// Stable block identifiers for world saving.
enum BlockType: UInt8, Codable, CaseIterable {
    case air = 0
    case grass = 1
    case dirt = 2
    case stone = 3
    case sand = 4
    case wood = 5
    case leaves = 6
    case water = 7
}

// MARK: - Chunk Coordinates

struct ChunkCoordinate: Hashable, Codable {
    let x: Int
    let z: Int
}

// MARK: - Voxel Chunk

/// A compact 16 x 32 x 16 voxel region.
/// Index order: X, Z, Y.
struct VoxelChunk: Codable {

    static let width = 16
    static let height = 32
    static let depth = 16

    let coordinate: ChunkCoordinate
    private(set) var blocks: [UInt8]

    init(coordinate: ChunkCoordinate) {
        self.coordinate = coordinate

        self.blocks = Array(
            repeating: BlockType.air.rawValue,
            count: Self.width * Self.height * Self.depth
        )
    }

    init(
        coordinate: ChunkCoordinate,
        blocks: [UInt8]
    ) throws {

        let expectedCount =
            Self.width * Self.height * Self.depth

        guard blocks.count == expectedCount else {
            throw WorldDataError.invalidChunkSize
        }

        self.coordinate = coordinate
        self.blocks = blocks
    }

    func block(
        x: Int,
        y: Int,
        z: Int
    ) -> BlockType {

        guard Self.contains(x: x, y: y, z: z) else {
            return .air
        }

        let index = Self.index(x: x, y: y, z: z)

        return BlockType(rawValue: blocks[index]) ?? .air
    }

    mutating func setBlock(
        _ block: BlockType,
        x: Int,
        y: Int,
        z: Int
    ) {

        guard Self.contains(x: x, y: y, z: z) else {
            return
        }

        blocks[Self.index(x: x, y: y, z: z)] = block.rawValue
    }

    static func contains(
        x: Int,
        y: Int,
        z: Int
    ) -> Bool {

        (0..<width).contains(x)
            && (0..<height).contains(y)
            && (0..<depth).contains(z)
    }

    private static func index(
        x: Int,
        y: Int,
        z: Int
    ) -> Int {

        (x * depth + z) * height + y
    }
}

// MARK: - World Errors

enum WorldDataError: Error {
    case invalidChunkSize
    case invalidWorldName
}

// MARK: - World Generator

/// Deterministic starter terrain generator.
enum WorldGenerator {

    static let seaLevel = 8

    static func makeChunk(
        at coordinate: ChunkCoordinate,
        seed: UInt64
    ) -> VoxelChunk {

        var chunk = VoxelChunk(coordinate: coordinate)

        for localX in 0..<VoxelChunk.width {
            for localZ in 0..<VoxelChunk.depth {

                let worldX =
                    coordinate.x * VoxelChunk.width + localX

                let worldZ =
                    coordinate.z * VoxelChunk.depth + localZ

                let height = terrainHeight(
                    x: worldX,
                    z: worldZ,
                    seed: seed
                )

                for y in 0...min(
                    height,
                    VoxelChunk.height - 1
                ) {

                    let block: BlockType

                    if y == height {
                        block = height <= seaLevel ? .sand : .grass

                    } else if y >= height - 3 {
                        block = height <= seaLevel ? .sand : .dirt

                    } else {
                        block = .stone
                    }

                    chunk.setBlock(
                        block,
                        x: localX,
                        y: y,
                        z: localZ
                    )
                }

                if height < seaLevel {
                    for y in (height + 1)...seaLevel {

                        if y < VoxelChunk.height {
                            chunk.setBlock(
                                .water,
                                x: localX,
                                y: y,
                                z: localZ
                            )
                        }
                    }
                }
            }
        }

        return chunk
    }

    private static func terrainHeight(
        x: Int,
        z: Int,
        seed: UInt64
    ) -> Int {

        let seedOffset =
            Double(seed % 10_000) * 0.0001

        let broad =
            sin(Double(x) * 0.105 + seedOffset) * 2.2

        let detail =
            cos(Double(z) * 0.087 - seedOffset) * 1.7

        let ridge =
            sin(Double(x + z) * 0.043) * 1.1

        return max(
            3,
            min(
                VoxelChunk.height - 2,
                9 + Int((broad + detail + ridge).rounded())
            )
        )
    }
}

// MARK: - Saved World

struct SavedWorld: Codable, Identifiable {

    let id: UUID
    var name: String

    let seed: UInt64
    let createdAt: Date

    var updatedAt: Date
    var chunks: [VoxelChunk]

    init(
        name: String,
        seed: UInt64 = UInt64.random(
            in: 1...UInt64.max
        )
    ) {

        self.id = UUID()
        self.name = name
        self.seed = seed

        self.createdAt = Date()
        self.updatedAt = Date()

        self.chunks = []
    }
}

// MARK: - World Storage

/// Local JSON persistence for worlds and their chunks.
final class WorldStore {

    private let fileManager: FileManager
    private let worldsDirectory: URL

    init(
        fileManager: FileManager = .default
    ) throws {

        self.fileManager = fileManager

        let documents = try fileManager.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        self.worldsDirectory =
            documents.appendingPathComponent(
                "Worlds",
                isDirectory: true
            )

        try fileManager.createDirectory(
            at: worldsDirectory,
            withIntermediateDirectories: true
        )
    }

    // Save world

    func save(_ world: SavedWorld) throws {

        var updatedWorld = world
        updatedWorld.updatedAt = Date()

        let encoder = JSONEncoder()

        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]

        let data = try encoder.encode(updatedWorld)

        try data.write(
            to: worldURL(for: updatedWorld.id),
            options: [
                .atomic,
                .completeFileProtectionUnlessOpen
            ]
        )
    }

    // Load world

    func load(id: UUID) throws -> SavedWorld {

        let data = try Data(
            contentsOf: worldURL(for: id)
        )

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return try decoder.decode(
            SavedWorld.self,
            from: data
        )
    }

    // List saved worlds

    func listWorlds() throws -> [SavedWorld] {

        let urls = try fileManager.contentsOfDirectory(
            at: worldsDirectory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )

        return try urls
            .filter { $0.pathExtension == "json" }
            .compactMap { url in

                let data = try Data(contentsOf: url)

                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601

                return try decoder.decode(
                    SavedWorld.self,
                    from: data
                )
            }
            .sorted {
                $0.updatedAt > $1.updatedAt
            }
    }

    // Delete world

    func delete(id: UUID) throws {

        let url = worldURL(for: id)

        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }

    private func worldURL(for id: UUID) -> URL {

        worldsDirectory
            .appendingPathComponent(id.uuidString)
            .appendingPathExtension("json")
    }
}
