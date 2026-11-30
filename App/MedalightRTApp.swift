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
        MetalView()
            .ignoresSafeArea()
            .statusBarHidden(true)
    }
}
