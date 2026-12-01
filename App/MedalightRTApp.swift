
import SwiftUI
import UIKit

@main
struct MedalightRTApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self)
    var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        .landscape
    }
}

final class GameInput: ObservableObject {
    @Published var moveX: Float = 0
    @Published var moveY: Float = 0
    @Published var yaw: Float = 0
    @Published var pitch: Float = -0.18

    func setMovement(x: Float, y: Float) {
        moveX = max(-1, min(1, x))
        moveY = max(-1, min(1, y))
    }

    func rotate(dx: Float, dy: Float) {
        yaw += dx
        pitch = max(-1.2, min(0.65, pitch + dy))
    }
}

struct ContentView: View {
    @StateObject private var input = GameInput()
    @State private var lastLookTranslation = CGSize.zero

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                MetalView(input: input)
                    .ignoresSafeArea()

                Color.clear
                    .contentShape(Rectangle())
                    .frame(
                        width: geometry.size.width * 0.58,
                        height: geometry.size.height
                    )
                    .position(
                        x: geometry.size.width * 0.71,
                        y: geometry.size.height * 0.5
                    )
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                let dx = value.translation.width
                                    - lastLookTranslation.width
                                let dy = value.translation.height
                                    - lastLookTranslation.height

                                input.rotate(
                                    dx: Float(dx * 0.004),
                                    dy: Float(-dy * 0.004)
                                )

                                lastLookTranslation = value.translation
                            }
                            .onEnded { _ in
                                lastLookTranslation = .zero
                            }
                    )

                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.8), radius: 2)

                ZStack {
                    Circle()
                        .fill(.black.opacity(0.25))
                        .overlay(
                            Circle()
                                .stroke(.white.opacity(0.45), lineWidth: 2)
                        )
                        .frame(width: 112, height: 112)

                    Circle()
                        .fill(.white.opacity(0.55))
                        .overlay(
                            Circle()
                                .stroke(.white.opacity(0.8), lineWidth: 1)
                        )
                        .frame(width: 48, height: 48)
                        .offset(
                            x: CGFloat(input.moveX) * 32,
                            y: CGFloat(-input.moveY) * 32
                        )
                }
                .position(
                    x: 82,
                    y: geometry.size.height - 88
                )
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let x = max(
                                -1,
                                min(1, value.translation.width / 42)
                            )
                            let y = max(
                                -1,
                                min(1, -value.translation.height / 42)
                            )

                            input.setMovement(
                                x: Float(x),
                                y: Float(y)
                            )
                        }
                        .onEnded { _ in
                            input.setMovement(x: 0, y: 0)
                        }
                )
            }
            .ignoresSafeArea()
        }
        .statusBarHidden(true)
    }
}
