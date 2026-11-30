import SwiftUI

@main
struct MedalightRTApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        ZStack {
            MetalView()
                .ignoresSafeArea()

            VStack(spacing: 8) {
                Text("MedalightRT")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(.white)

                Text("Metal GPU Renderer")
                    .font(.system(size: 16))
                    .foregroundStyle(.white.opacity(0.8))

                Text("Render Test v2")
                    .font(.system(size: 12))
                    .foregroundStyle(.green)
            }
        }
    }
}
