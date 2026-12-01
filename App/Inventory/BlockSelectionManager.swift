
import Foundation
import Combine

final class BlockSelectionManager: ObservableObject {

    @Published private(set) var targetedBlock: BlockCoordinate?
    @Published private(set) var targetedBlockType: BlockType?

    @Published private(set) var adjacentPlacementBlock: BlockCoordinate?

    @Published private(set) var isTargetingBlock: Bool = false

    var selectedBlock: BlockType {
        inventory.hotbar.selectedBlock
    }

    private let inventory: InventoryModel

    init(inventory: InventoryModel) {
        self.inventory = inventory
    }

    func updateTarget(
        from hit: BlockRaycastHit?
    ) {
        guard let hit = hit else {
            clearTarget()
            return
        }

        targetedBlock = hit.coordinate
        targetedBlockType = hit.blockType
        adjacentPlacementBlock = hit.adjacentCoordinate
        isTargetingBlock = true
    }

    func clearTarget() {
        targetedBlock = nil
        targetedBlockType = nil
        adjacentPlacementBlock = nil
        isTargetingBlock = false
    }

    func selectHotbarSlot(_ index: Int) {
        inventory.hotbar.selectSlot(index)
    }

    func selectNextBlock() {
        inventory.hotbar.selectNext()
    }

    func selectPreviousBlock() {
        inventory.hotbar.selectPrevious()
    }

    func canBreakTarget() -> Bool {
        guard isTargetingBlock else {
            return false
        }

        guard let block = targetedBlockType else {
            return false
        }

        return block != .air
    }

    func canPlaceSelectedBlock() -> Bool {
        guard inventory.hotbar.canPlaceSelectedBlock else {
            return false
        }

        return adjacentPlacementBlock != nil
    }
}
