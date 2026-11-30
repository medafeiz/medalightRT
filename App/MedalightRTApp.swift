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
            Color.black
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Text("MedalightRT")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white)

                Text("Rendering Sandbox")
                    .font(.system(size: 16))
                    .foregroundStyle(.gray)

                Text("Build Pipeline Test v1")
                    .font(.system(size: 12))
                    .foregroundStyle(.green)
            }
        }
    }
}
