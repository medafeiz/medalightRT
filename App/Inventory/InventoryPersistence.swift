
import Foundation

struct InventorySaveData: Codable {

    var mainSlots: [HotbarSlot]
    var hotbarSlots: [HotbarSlot]
    var selectedIndex: Int
    var isCreativeMode: Bool

    init(inventory: InventoryModel) {
        mainSlots = inventory.mainSlots
        hotbarSlots = inventory.hotbar.slots
        selectedIndex = inventory.hotbar.selectedIndex
        isCreativeMode = inventory.hotbar.isCreativeMode
    }

    func validated() -> InventorySaveData {
        var result = self

        result.mainSlots = Array(mainSlots.prefix(27))

        while result.mainSlots.count < 27 {
            let index = result.mainSlots.count

            result.mainSlots.append(
                HotbarSlot(
                    id: index,
                    block: .air,
                    count: 0
                )
            )
        }

        result.hotbarSlots = Array(hotbarSlots.prefix(9))

        while result.hotbarSlots.count < 9 {
            let index = result.hotbarSlots.count

            result.hotbarSlots.append(
                HotbarSlot(
                    id: index,
                    block: .air,
                    count: 0
                )
            )
        }

        result.selectedIndex = min(
            max(selectedIndex, 0),
            8
        )

        for index in result.mainSlots.indices {
            result.mainSlots[index].id = index
            result.mainSlots[index].count = min(
                max(result.mainSlots[index].count, 0),
                64
            )

            if result.mainSlots[index].count == 0 {
                result.mainSlots[index].block = .air
            }
        }

        for index in result.hotbarSlots.indices {
            result.hotbarSlots[index].id = index
            result.hotbarSlots[index].count = min(
                max(result.hotbarSlots[index].count, 0),
                64
            )

            if result.hotbarSlots[index].count == 0 {
                result.hotbarSlots[index].block = .air
            }
        }

        return result
    }
}

final class InventoryPersistence {

    private let fileManager = FileManager.default

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    private let decoder = JSONDecoder()

    private func inventoryURL(for worldID: String) throws -> URL {
        let safeID = worldID.filter {
            $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_"
        }

        guard !safeID.isEmpty else {
            throw InventoryPersistenceError.invalidWorldID
        }

        let documents = fileManager.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        let directory = documents
            .appendingPathComponent("Worlds", isDirectory: true)
            .appendingPathComponent(safeID, isDirectory: true)

        try fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        return directory.appendingPathComponent("inventory.json")
    }

    func save(
        inventory: InventoryModel,
        worldID: String
    ) throws {
        let data = InventorySaveData(
            inventory: inventory
        ).validated()

        let encoded = try encoder.encode(data)
        let url = try inventoryURL(for: worldID)

        try encoded.write(
            to: url,
            options: .atomic
        )
    }

    func load(
        worldID: String
    ) throws -> InventorySaveData? {
        let url = try inventoryURL(for: worldID)

        guard fileManager.fileExists(atPath: url.path) else {
            return nil
        }

        let data = try Data(contentsOf: url)

        let decoded = try decoder.decode(
            InventorySaveData.self,
            from: data
        )

        return decoded.validated()
    }

    func delete(worldID: String) throws {
        let url = try inventoryURL(for: worldID)

        guard fileManager.fileExists(atPath: url.path) else {
            return
        }

        try fileManager.removeItem(at: url)
    }
}

enum InventoryPersistenceError: Error {
    case invalidWorldID
}
