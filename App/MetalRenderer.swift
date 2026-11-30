import SwiftUI
import MetalKit
import UIKit

struct MetalView: UIViewRepresentable {

    func makeCoordinator() -> Renderer {
        Renderer()
    }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView()

        view.device = MTLCreateSystemDefaultDevice()
        view.delegate = context.coordinator
        view.clearColor = MTLClearColor(
            red: 0.05,
            green: 0.05,
            blue: 0.08,
            alpha: 1.0
        )

        view.colorPixelFormat = .bgra8Unorm
        view.preferredFramesPerSecond = 30
        view.isPaused = false
        view.enableSetNeedsDisplay = false

        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {
    }
}

final class Renderer: NSObject, MTKViewDelegate {

    private var pipelineState: MTLRenderPipelineState?
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue

    override init() {
        guard let device = MTLCreateSystemDefaultDevice(),
              let commandQueue = device.makeCommandQueue() else {
            fatalError("Metal is not supported")
        }

        self.device = device
        self.commandQueue = commandQueue

        super.init()
    }

    func mtkView(
        _ view: MTKView,
        drawableSizeWillChange size: CGSize
    ) {
    }

    func draw(in view: MTKView) {

        if pipelineState == nil {
            guard let library = device.makeDefaultLibrary(),
                  let vertexFunction = library.makeFunction(
                    name: "triangleVertex"
                  ),
                  let fragmentFunction = library.makeFunction(
                    name: "triangleFragment"
                  ) else {
                return
            }

            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertexFunction
            descriptor.fragmentFunction = fragmentFunction
            descriptor.colorAttachments[0].pixelFormat =
                view.colorPixelFormat

            do {
                pipelineState = try device.makeRenderPipelineState(
                    descriptor: descriptor
                )
            } catch {
                return
            }
        }

        guard let pipelineState = pipelineState,
              let descriptor = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(
                descriptor: descriptor
              ) else {
            return
        }

        encoder.setRenderPipelineState(pipelineState)

        encoder.drawPrimitives(
            type: .triangle,
            vertexStart: 0,
            vertexCount: 3
        )

        encoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
