
import Foundation
import Combine

struct HotbarSlot: Identifiable, Codable {
    let id: Int
    var block: BlockType
    var count: Int

    init(
        id: Int,
        block: BlockType,
        count: Int = 64
    ) {
        self.id = id
        self.block = block
        self.count = max(0, count)
    }

    var isEmpty: Bool {
        count <= 0 || block == .air
    }
}

final class HotbarModel: ObservableObject {

    static let slotCount = 9

    @Published private(set) var slots: [HotbarSlot]

    @Published private(set) var selectedIndex: Int = 0

    @Published var isCreativeMode: Bool = true

    init() {
        slots = [
            HotbarSlot(id: 0, block: .grass),
            HotbarSlot(id: 1, block: .dirt),
            HotbarSlot(id: 2, block: .stone),
            HotbarSlot(id: 3, block: .sand),
            HotbarSlot(id: 4, block: .wood),
            HotbarSlot(id: 5, block: .leaves),
            HotbarSlot(id: 6, block: .water),
            HotbarSlot(id: 7, block: .stone),
            HotbarSlot(id: 8, block: .dirt)
        ]
    }

    var selectedSlot: HotbarSlot {
        slots[selectedIndex]
    }

    var selectedBlock: BlockType {
        selectedSlot.block
    }

    var canPlaceSelectedBlock: Bool {
        !selectedSlot.isEmpty
    }

    func selectSlot(_ index: Int) {
        guard slots.indices.contains(index) else {
            return
        }

        selectedIndex = index
    }

    func selectNext() {
        selectedIndex = (selectedIndex + 1) % Self.slotCount
    }

    func selectPrevious() {
        selectedIndex =
            (selectedIndex - 1 + Self.slotCount) % Self.slotCount
    }

    func setBlock(
        _ block: BlockType,
        at index: Int,
        count: Int = 64
    ) {
        guard slots.indices.contains(index) else {
            return
        }

        guard block != .air else {
            slots[index].block = .air
            slots[index].count = 0
            return
        }

        slots[index].block = block
        slots[index].count = max(0, count)
    }

    @discardableResult
    func addBlock(
        _ block: BlockType,
        amount: Int = 1
    ) -> Int {
        guard block != .air, amount > 0 else {
            return amount
        }

        var remaining = amount

        // Tambah kepada slot yang mempunyai blok sama.
        for index in slots.indices {
            guard slots[index].block == block else {
                continue
            }

            let availableSpace = 64 - slots[index].count

            guard availableSpace > 0 else {
                continue
            }

            let added = min(availableSpace, remaining)

            slots[index].count += added
            remaining -= added

            if remaining == 0 {
                return 0
            }
        }

        // Cari slot kosong.
        for index in slots.indices {
            guard slots[index].isEmpty else {
                continue
            }

            let added = min(64, remaining)

            slots[index].block = block
            slots[index].count = added
            remaining -= added

            if remaining == 0 {
                return 0
            }
        }

        return remaining
    }

    @discardableResult
    func consumeSelectedBlock(
        amount: Int = 1
    ) -> Bool {
        guard amount > 0 else {
            return false
        }

        guard canPlaceSelectedBlock else {
            return false
        }

        if isCreativeMode {
            return true
        }

        guard slots[selectedIndex].count >= amount else {
            return false
        }

        slots[selectedIndex].count -= amount

        if slots[selectedIndex].count == 0 {
            slots[selectedIndex].block = .air
        }

        return true
    }

    func clearSlot(_ index: Int) {
        guard slots.indices.contains(index) else {
            return
        }

        slots[index].block = .air
        slots[index].count = 0
    }

    func clearAll() {
        for index in slots.indices {
            slots[index].block = .air
            slots[index].count = 0
        }

        selectedIndex = 0
    }

    func restoreDefault() {
        slots = [
            HotbarSlot(id: 0, block: .grass),
            HotbarSlot(id: 1, block: .dirt),
            HotbarSlot(id: 2, block: .stone),
            HotbarSlot(id: 3, block: .sand),
            HotbarSlot(id: 4, block: .wood),
            HotbarSlot(id: 5, block: .leaves),
            HotbarSlot(id: 6, block: .water),
            HotbarSlot(id: 7, block: .stone),
            HotbarSlot(id: 8, block: .dirt)
        ]

        selectedIndex = 0
    }
}
