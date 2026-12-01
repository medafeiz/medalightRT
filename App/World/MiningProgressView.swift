
import SwiftUI

struct MiningProgressView: View {

    @ObservedObject var miningSystem: BlockBreakingSystem

    var body: some View {
        Group {
            if miningSystem.isBreaking {
                VStack(spacing: 6) {

                    Text("BREAKING BLOCK")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {

                            Capsule()
                                .fill(Color.black.opacity(0.65))

                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            .yellow,
                                            .orange
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: geometry.size.width *
                                    CGFloat(min(max(miningSystem.progress, 0), 1))
                                )
                        }
                    }
                    .frame(width: 150, height: 8)

                    Text(
                        "\(Int(min(max(miningSystem.progress, 0), 1) * 100))%"
                    )
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                    .monospacedDigit()
                }
                .padding(10)
                .background(Color.black.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.12), value: miningSystem.isBreaking)
    }
}
