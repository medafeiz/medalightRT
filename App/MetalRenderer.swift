import SwiftUI
import MetalKit
import simd
import QuartzCore

struct MetalView: UIViewRepresentable {
    func makeCoordinator() -> Renderer {
        Renderer()
    }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView()
        view.device = MTLCreateSystemDefaultDevice()
        view.delegate = context.coordinator
        view.colorPixelFormat = .bgra8Unorm
        view.depthStencilPixelFormat = .depth32Float
        view.clearColor = MTLClearColor(
            red: 0.035, green: 0.045, blue: 0.07, alpha: 1
        )
        view.preferredFramesPerSecond = 30
        view.isPaused = false
        view.enableSetNeedsDisplay = false
        view.framebufferOnly = true
        view.autoResizeDrawable = true

        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {}
}

final class Renderer: NSObject, MTKViewDelegate {

    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private var pipeline: MTLRenderPipelineState?
    private var depthState: MTLDepthStencilState?
    private var vertexBuffer: MTLBuffer?
    private var startTime: CFTimeInterval = CACurrentMediaTime()

    override init() {
        guard let device = MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue() else {
            fatalError("Metal unavailable")
        }

        self.device = device
        self.commandQueue = queue

        super.init()

        buildCube()
        buildPipeline()
    }

    private func buildCube() {
        let vertices: [CubeVertex] = [
            // Front
            v(-1,-1, 1, 0,0,1), v( 1,-1, 1, 0,0,1), v( 1, 1, 1, 0,0,1),
            v(-1,-1, 1, 0,0,1), v( 1, 1, 1, 0,0,1), v(-1, 1, 1, 0,0,1),

            // Back
            v( 1,-1,-1, 0,0,-1), v(-1,-1,-1, 0,0,-1), v(-1, 1,-1, 0,0,-1),
            v( 1,-1,-1, 0,0,-1), v(-1, 1,-1, 0,0,-1), v( 1, 1,-1, 0,0,-1),

            // Left
            v(-1,-1,-1,-1,0,0), v(-1,-1, 1,-1,0,0), v(-1, 1, 1,-1,0,0),
            v(-1,-1,-1,-1,0,0), v(-1, 1, 1,-1,0,0), v(-1, 1,-1,-1,0,0),

            // Right
            v(1,-1, 1,1,0,0), v(1,-1,-1,1,0,0), v(1, 1,-1,1,0,0),
            v(1,-1, 1,1,0,0), v(1, 1,-1,1,0,0), v(1, 1, 1,1,0,0),

            // Top
            v(-1,1, 1,0,1,0), v(1,1, 1,0,1,0), v(1,1,-1,0,1,0),
            v(-1,1, 1,0,1,0), v(1,1,-1,0,1,0), v(-1,1,-1,0,1,0),

            // Bottom
            v(-1,-1,-1,0,-1,0), v(1,-1,-1,0,-1,0), v(1,-1, 1,0,-1,0),
            v(-1,-1,-1,0,-1,0), v(1,-1, 1,0,-1,0), v(-1,-1, 1,0,-1,0)
        ]

        vertexBuffer = device.makeBuffer(
            bytes: vertices,
            length: MemoryLayout<CubeVertex>.stride * vertices.count,
            options: .storageModeShared
        )
    }

    private func buildPipeline() {
        guard let library = device.makeDefaultLibrary(),
              let vertex = library.makeFunction(name: "cubeVertex"),
              let fragment = library.makeFunction(name: "cubeFragment") else {
            fatalError("Metal shader functions missing")
        }

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertex
        descriptor.fragmentFunction = fragment
        descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        descriptor.depthAttachmentPixelFormat = .depth32Float

        do {
            pipeline = try device.makeRenderPipelineState(
                descriptor: descriptor
            )
        } catch {
            fatalError("Pipeline creation failed: \(error)")
        }

        let depthDescriptor = MTLDepthStencilDescriptor()
        depthDescriptor.depthCompareFunction = .less
        depthDescriptor.isDepthWriteEnabled = true
        depthState = device.makeDepthStencilState(
            descriptor: depthDescriptor
        )
    }

    func mtkView(
        _ view: MTKView,
        drawableSizeWillChange size: CGSize
    ) {}

    func draw(in view: MTKView) {
        guard let pipeline,
              let depthState,
              let vertexBuffer,
              let descriptor = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(
                descriptor: descriptor
              ) else {
            return
        }

        let size = view.drawableSize
        guard size.width > 0, size.height > 0 else { return }

        let elapsed = Float(CACurrentMediaTime() - startTime)

        let aspect = Float(size.width / size.height)
        let projection = perspective(
            fov: 65 * (.pi / 180),
            aspect: aspect,
            near: 0.1,
            far: 100
        )

        let viewMatrix = matrix(
            translation: SIMD3<Float>(0, 0, -5)
        )

        let rotation = rotationY(elapsed * 0.7)
            * rotationX(elapsed * 0.35)

        let model = rotation
        let mvp = projection * viewMatrix * model

        var uniforms = CubeUniforms(
            mvp: mvp,
            model: model,
            lightDirection: SIMD3<Float>(-0.4, 0.8, 0.5)
        )

        encoder.setRenderPipelineState(pipeline)
        encoder.setDepthStencilState(depthState)
        encoder.setVertexBuffer(vertexBuffer, offset: 0, index: 0)
        encoder.setVertexBytes(
            &uniforms,
            length: MemoryLayout<CubeUniforms>.stride,
            index: 1
        )
            encoder.setFragmentBytes(
            &uniforms,
            length: MemoryLayout<CubeUniforms>.stride,
            index: 1
        )
        encoder.drawPrimitives(
            type: .triangle,
            vertexStart: 0,
            vertexCount: 36
        )

        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}

struct CubeVertex {
    var position: SIMD3<Float>
    var normal: SIMD3<Float>
}

struct CubeUniforms {
    var mvp: simd_float4x4
    var model: simd_float4x4
    var lightDirection: SIMD3<Float>
}

private func v(
    _ x: Float, _ y: Float, _ z: Float,
    _ nx: Float, _ ny: Float, _ nz: Float
) -> CubeVertex {
    CubeVertex(
        position: SIMD3<Float>(x,y,z),
        normal: SIMD3<Float>(nx,ny,nz)
    )
}

private func matrix(
    translation: SIMD3<Float>
) -> simd_float4x4 {
    simd_float4x4(
        columns: (
            SIMD4<Float>(1,0,0,0),
            SIMD4<Float>(0,1,0,0),
            SIMD4<Float>(0,0,1,0),
            SIMD4<Float>(translation.x,translation.y,translation.z,1)
        )
    )
}

private func rotationX(_ angle: Float) -> simd_float4x4 {
    let c = cos(angle), s = sin(angle)
    return simd_float4x4(columns: (
        SIMD4<Float>(1,0,0,0),
        SIMD4<Float>(0,c,s,0),
        SIMD4<Float>(0,-s,c,0),
        SIMD4<Float>(0,0,0,1)
    ))
}

private func rotationY(_ angle: Float) -> simd_float4x4 {
    let c = cos(angle), s = sin(angle)
    return simd_float4x4(columns: (
        SIMD4<Float>(c,0,-s,0),
        SIMD4<Float>(0,1,0,0),
        SIMD4<Float>(s,0,c,0),
        SIMD4<Float>(0,0,0,1)
    ))
}

private func perspective(
    fov: Float,
    aspect: Float,
    near: Float,
    far: Float
) -> simd_float4x4 {
    let y = 1 / tan(fov / 2)
    let x = y / aspect
    let z = far / (near - far)

    return simd_float4x4(columns: (
        SIMD4<Float>(x,0,0,0),
        SIMD4<Float>(0,y,0,0),
        SIMD4<Float>(0,0,z,-1),
        SIMD4<Float>(0,0,z * near,0)
    ))
}
