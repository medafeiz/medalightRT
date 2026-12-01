
import Foundation
import Combine

final class InventoryModel: ObservableObject {

    static let mainInventorySize = 27
    static let hotbarSize = 9
    static let maximumStackSize = 64

    @Published private(set) var mainSlots: [HotbarSlot]
    @Published private(set) var hotbar: HotbarModel

    @Published var isInventoryOpen: Bool = false

    init() {
        mainSlots = (0..<Self.mainInventorySize).map {
            HotbarSlot(id: $0, block: .air, count: 0)
        }

        hotbar = HotbarModel()
    }

    var selectedBlock: BlockType {
        hotbar.selectedBlock
    }

    func open() {
        isInventoryOpen = true
    }

    func close() {
        isInventoryOpen = false
    }

    func toggle() {
        isInventoryOpen.toggle()
    }

    @discardableResult
    func addItem(
        _ block: BlockType,
        amount: Int = 1
    ) -> Int {
        guard block != .air, amount > 0 else {
            return amount
        }

        var remaining = amount

        // Cuba isi stack sedia ada dalam inventory utama.
        remaining = insertIntoMainInventory(
            block,
            amount: remaining
        )

        // Kemudian cuba hotbar.
        if remaining > 0 {
            remaining = hotbar.addBlock(
                block,
                amount: remaining
            )
        }

        return remaining
    }

    @discardableResult
    private func insertIntoMainInventory(
        _ block: BlockType,
        amount: Int
    ) -> Int {
        var remaining = amount

        for index in mainSlots.indices {
            guard mainSlots[index].block == block else {
                continue
            }

            let available =
                Self.maximumStackSize - mainSlots[index].count

            guard available > 0 else {
                continue
            }

            let added = min(available, remaining)

            mainSlots[index].count += added
            remaining -= added

            if remaining == 0 {
                return 0
            }
        }

        for index in mainSlots.indices {
            guard mainSlots[index].isEmpty else {
                continue
            }

            let added = min(
                Self.maximumStackSize,
                remaining
            )

            mainSlots[index].block = block
            mainSlots[index].count = added
            remaining -= added

            if remaining == 0 {
                return 0
            }
        }

        return remaining
    }

    @discardableResult
    func moveMainSlotToHotbar(
        mainIndex: Int,
        hotbarIndex: Int
    ) -> Bool {
        guard mainSlots.indices.contains(mainIndex) else {
            return false
        }

        guard (0..<Self.hotbarSize).contains(hotbarIndex) else {
            return false
        }

        let source = mainSlots[mainIndex]

        guard !source.isEmpty else {
            return false
        }

        let destination = hotbar.slots[hotbarIndex]

        if destination.isEmpty {
            hotbar.setBlock(
                source.block,
                at: hotbarIndex,
                count: source.count
            )

            clearMainSlot(mainIndex)
            return true
        }

        if destination.block == source.block {
            let available =
                Self.maximumStackSize - destination.count

            guard available > 0 else {
                return false
            }

            let moved = min(available, source.count)

            hotbar.setBlock(
                destination.block,
                at: hotbarIndex,
                count: destination.count + moved
            )

            mainSlots[mainIndex].count -= moved

            if mainSlots[mainIndex].count <= 0 {
                clearMainSlot(mainIndex)
            }

            return true
        }

        return false
    }

    @discardableResult
    func moveHotbarToMain(
        hotbarIndex: Int,
        mainIndex: Int
    ) -> Bool {
        guard (0..<Self.hotbarSize).contains(hotbarIndex) else {
            return false
        }

        guard mainSlots.indices.contains(mainIndex) else {
            return false
        }

        let source = hotbar.slots[hotbarIndex]

        guard !source.isEmpty else {
            return false
        }

        let destination = mainSlots[mainIndex]

        if destination.isEmpty {
            mainSlots[mainIndex] = HotbarSlot(
                id: mainIndex,
                block: source.block,
                count: source.count
            )

            hotbar.clearSlot(hotbarIndex)
            return true
        }

        if destination.block == source.block {
            let available =
                Self.maximumStackSize - destination.count

            guard available > 0 else {
                return false
            }

            let moved = min(available, source.count)

            mainSlots[mainIndex].count += moved

            hotbar.setBlock(
                source.block,
                at: hotbarIndex,
                count: source.count - moved
            )

            return true
        }

        return false
    }

    func clearMainSlot(_ index: Int) {
        guard mainSlots.indices.contains(index) else {
            return
        }

        mainSlots[index] = HotbarSlot(
            id: index,
            block: .air,
            count: 0
        )
    }

    func clearInventory() {
        for index in mainSlots.indices {
            clearMainSlot(index)
        }

        hotbar.clearAll()
    }

    func restoreDefaults() {
        clearInventory()
        hotbar.restoreDefault()
    }
}
