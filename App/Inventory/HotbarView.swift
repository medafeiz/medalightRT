
import SwiftUI

struct HotbarView: View {

    @ObservedObject var inventory: InventoryModel

    private let slotSpacing: CGFloat = 5

    var body: some View {
        HStack(spacing: slotSpacing) {
            ForEach(0..<InventoryModel.hotbarSize, id: \.self) { index in
                hotbarSlot(index)
            }
        }
        .padding(7)
        .background(Color.black.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        }
    }

    private func hotbarSlot(_ index: Int) -> some View {
        let slot = inventory.hotbar.slots[index]
        let selected = inventory.hotbar.selectedIndex == index

        return Button {
            inventory.hotbar.selectSlot(index)
        } label: {
            ZStack(alignment: .bottomTrailing) {

                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        selected
                        ? Color.white.opacity(0.24)
                        : Color.black.opacity(0.35)
                    )

                RoundedRectangle(cornerRadius: 6)
                    .stroke(
                        selected ? Color.yellow : Color.white.opacity(0.3),
                        lineWidth: selected ? 2.5 : 1
                    )

                if !slot.isEmpty {
                    VStack(spacing: 2) {
                        Image(systemName: iconName(for: slot.block))
                            .font(.system(size: 20))
                            .foregroundColor(color(for: slot.block))

                        Text(slot.block.displayName)
                            .font(.system(size: 8, weight: .medium))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    .padding(.bottom, 3)

                    Text("\(slot.count)")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.white)
                        .padding(4)
                }

                Text("\(index + 1)")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white.opacity(0.65))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(4)
            }
            .frame(width: 48, height: 48)
        }
        .buttonStyle(.plain)
    }

    private func iconName(for block: BlockType) -> String {
        switch block {
        case .air: return "square"
        case .grass: return "leaf.fill"
        case .dirt: return "square.fill"
        case .stone: return "cube.fill"
        case .sand: return "circle.grid.2x2.fill"
        case .wood: return "tree.fill"
        case .leaves: return "leaf"
        case .water: return "drop.fill"
        }
    }

    private func color(for block: BlockType) -> Color {
        switch block {
        case .air: return .clear
        case .grass: return .green
        case .dirt: return .brown
        case .stone: return .gray
        case .sand: return .yellow
        case .wood: return Color(red: 0.55, green: 0.32, blue: 0.16)
        case .leaves: return .green.opacity(0.7)
        case .water: return .cyan
        }
    }
}
