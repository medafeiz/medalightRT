
import Foundation

enum ItemType: String, Codable, CaseIterable, Identifiable {
    case grassBlock
    case dirtBlock
    case stoneBlock
    case sandBlock
    case woodBlock
    case leavesBlock
    case waterBucket

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .grassBlock: return "Grass Block"
        case .dirtBlock: return "Dirt"
        case .stoneBlock: return "Stone"
        case .sandBlock: return "Sand"
        case .woodBlock: return "Wood"
        case .leavesBlock: return "Leaves"
        case .waterBucket: return "Water Bucket"
        }
    }

    var maximumStackSize: Int {
        switch self {
        case .waterBucket:
            return 1
        default:
            return 64
        }
    }

    var isPlaceable: Bool {
        true
    }

    var blockType: BlockType {
        switch self {
        case .grassBlock: return .grass
        case .dirtBlock: return .dirt
        case .stoneBlock: return .stone
        case .sandBlock: return .sand
        case .woodBlock: return .wood
        case .leavesBlock: return .leaves
        case .waterBucket: return .water
        }
    }

    static func from(block: BlockType) -> ItemType? {
        switch block {
        case .air:
            return nil
        case .grass:
            return .grassBlock
        case .dirt:
            return .dirtBlock
        case .stone:
            return .stoneBlock
        case .sand:
            return .sandBlock
        case .wood:
            return .woodBlock
        case .leaves:
            return .leavesBlock
        case .water:
            return .waterBucket
        }
    }
}

struct BlockItemMapping {

    static func item(for block: BlockType) -> ItemType? {
        ItemType.from(block: block)
    }

    static func block(for item: ItemType) -> BlockType {
        item.blockType
    }

    static func displayName(for block: BlockType) -> String {
        ItemType.from(block: block)?.displayName ?? "Empty"
    }

    static func canPlace(_ item: ItemType) -> Bool {
        item.isPlaceable
    }

    static func stackLimit(for item: ItemType) -> Int {
        item.maximumStackSize
    }
}
