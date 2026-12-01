
import Foundation

final class BlockPlacementSystem {

    private let interaction: BlockInteraction
    private let inventory: InventoryModel

    var placementReach: Float = 6.0

    var onBlockPlaced: ((BlockCoordinate, BlockType) -> Void)?

    init(
        interaction: BlockInteraction,
        inventory: InventoryModel
    ) {
        self.interaction = interaction
        self.inventory = inventory
    }

    @discardableResult
    func placeBlock(
        at coordinate: BlockCoordinate
    ) -> Bool {

        let selectedBlock = inventory.hotbar.selectedBlock

        guard selectedBlock != .air else {
            return false
        }

        guard inventory.hotbar.canPlaceSelectedBlock else {
            return false
        }

        // Semak sama ada inventory membenarkan penggunaan blok.
        guard inventory.hotbar.consumeSelectedBlock() else {
            return false
        }

        let success = interaction.placeBlock(
            selectedBlock,
            at: coordinate
        )

        if success {
            onBlockPlaced?(coordinate, selectedBlock)
            return true
        }

        // Pulangkan blok jika placement gagal.
        if !inventory.hotbar.isCreativeMode {
            _ = inventory.addItem(selectedBlock, amount: 1)
        }

        return false
    }

    func placeAtTarget(
        using selection: BlockSelectionManager
    ) -> Bool {

        guard let coordinate = selection.adjacentPlacementBlock else {
            return false
        }

        return placeBlock(at: coordinate)
    }
}
