
import SwiftUI

struct InventoryView: View {

    @ObservedObject var inventory: InventoryModel

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 8),
        count: 9
    )

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()

            VStack(spacing: 18) {

                HStack {
                    Text("INVENTORY")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)

                    Spacer()

                    Button {
                        inventory.close()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }

                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(0..<InventoryModel.mainInventorySize, id: \.self) { index in
                        slotView(
                            slot: inventory.mainSlots[index],
                            selected: false
                        ) {
                            moveMainSlot(index)
                        }
                    }
                }

                Divider()
                    .overlay(Color.white.opacity(0.35))

                HStack(spacing: 8) {
                    ForEach(0..<InventoryModel.hotbarSize, id: \.self) { index in
                        slotView(
                            slot: inventory.hotbar.slots[index],
                            selected: inventory.hotbar.selectedIndex == index
                        ) {
                            inventory.hotbar.selectSlot(index)
                        }
                    }
                }

                HStack {
                    Text("Pilih slot untuk menggunakannya")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))

                    Spacer()

                    Button("CLOSE") {
                        inventory.close()
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                }
            }
            .padding(22)
            .frame(maxWidth: 650)
            .background(Color(white: 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            }
            .padding(24)
        }
    }

    @ViewBuilder
    private func slotView(
        slot: HotbarSlot,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack(alignment: .bottomTrailing) {

                RoundedRectangle(cornerRadius: 7)
                    .fill(
                        selected
                        ? Color.yellow.opacity(0.3)
                        : Color.white.opacity(0.09)
                    )

                RoundedRectangle(cornerRadius: 7)
                    .stroke(
                        selected ? Color.yellow : Color.white.opacity(0.2),
                        lineWidth: selected ? 2 : 1
                    )

                if !slot.isEmpty {
                    VStack(spacing: 3) {
                        Image(systemName: iconName(for: slot.block))
                            .font(.system(size: 22))
                            .foregroundColor(color(for: slot.block))

                        Text(slot.block.displayName)
                            .font(.system(size: 8, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .lineLimit(1)
                    }
                    .padding(3)

                    Text("\(slot.count)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .padding(4)
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
    }

    private func moveMainSlot(_ index: Int) {
        let source = inventory.mainSlots[index]

        guard !source.isEmpty else {
            return
        }

        // Pindahkan item ke slot hotbar yang sedang dipilih.
        _ = inventory.moveMainSlotToHotbar(
            mainIndex: index,
            hotbarIndex: inventory.hotbar.selectedIndex
        )
    }

    private func iconName(for block: BlockType) -> String {
        switch block {
        case .air:
            return "square"
        case .grass:
            return "leaf.fill"
        case .dirt:
            return "square.fill"
        case .stone:
            return "cube.fill"
        case .sand:
            return "circle.grid.2x2.fill"
        case .wood:
            return "tree.fill"
        case .leaves:
            return "leaf"
        case .water:
            return "drop.fill"
        }
    }

    private func color(for block: BlockType) -> Color {
        switch block {
        case .air:
            return .clear
        case .grass:
            return .green
        case .dirt:
            return .brown
        case .stone:
            return .gray
        case .sand:
            return .yellow
        case .wood:
            return Color(red: 0.55, green: 0.32, blue: 0.16)
        case .leaves:
            return .green.opacity(0.7)
        case .water:
            return .cyan
        }
    }
}

private extension BlockType {
    var displayName: String {
        switch self {
        case .air: return "Empty"
        case .grass: return "Grass"
        case .dirt: return "Dirt"
        case .stone: return "Stone"
        case .sand: return "Sand"
        case .wood: return "Wood"
        case .leaves: return "Leaves"
        case .water: return "Water"
        }
    }
}
