
import SwiftUI
import UIKit
import MetalKit
import simd
import QuartzCore

struct MetalView: UIViewRepresentable {
    let input: GameInput

    func makeCoordinator() -> Renderer {
        Renderer(input: input)
    }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView()
        view.device = MTLCreateSystemDefaultDevice()
        view.delegate = context.coordinator
        view.colorPixelFormat = .bgra8Unorm
        view.depthStencilPixelFormat = .depth32Float
        view.clearColor = MTLClearColor(
            red: 0.43, green: 0.68, blue: 0.91, alpha: 1
        )
        view.preferredFramesPerSecond = 30
        view.isPaused = false
        view.enableSetNeedsDisplay = false
        view.framebufferOnly = true
        view.autoResizeDrawable = true
        view.sampleCount = 1

        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {}
}

// MARK: - Voxel Vertex

struct VoxelVertex {
    var position: SIMD3<Float>
    var normal: SIMD3<Float>
    var color: SIMD3<Float>
}

// MARK: - GPU Uniforms

struct VoxelUniforms {
    var mvp: simd_float4x4
    var lightDirection: SIMD4<Float>
}

// MARK: - Renderer

final class Renderer: NSObject, MTKViewDelegate {

    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let input: GameInput

    private var pipeline: MTLRenderPipelineState?
    private var depthState: MTLDepthStencilState?
    private var vertexBuffer: MTLBuffer?
    private var vertexCount: Int = 0

    private var cameraPosition = SIMD3<Float>(16, 2.7, 39)
    private var lastFrameTime = CACurrentMediaTime()

    private let worldSize = 32

    init(input: GameInput) {
        guard let device = MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue() else {
            fatalError("Metal is unavailable on this device.")
        }

        self.device = device
        self.commandQueue = queue
        self.input = input

        super.init()

        buildWorld()
        buildPipeline()
    }

    // MARK: - Build Voxel World

    private func buildWorld() {
        var vertices: [VoxelVertex] = []

        // A flat 32 x 32 grass world.
        // Each block occupies one unit in world space.
        for x in 0..<worldSize {
            for z in 0..<worldSize {
                addBlock(
                    x: Float(x),
                    y: 0,
                    z: Float(z),
                    vertices: &vertices
                )
            }
        }

        vertexCount = vertices.count

        guard !vertices.isEmpty else {
            fatalError("Voxel world generated no vertices.")
        }

        vertexBuffer = device.makeBuffer(
            bytes: vertices,
            length: MemoryLayout<VoxelVertex>.stride * vertices.count,
            options: .storageModeShared
        )
    }

    private func addBlock(
        x: Float,
        y: Float,
        z: Float,
        vertices: inout [VoxelVertex]
    ) {
        let green = SIMD3<Float>(0.30, 0.68, 0.22)
        let dirt = SIMD3<Float>(0.43, 0.29, 0.16)
        let sideGreen = SIMD3<Float>(0.34, 0.53, 0.20)

        let x0 = x
        let x1 = x + 1
        let y0 = y
        let y1 = y + 1
        let z0 = z
        let z1 = z + 1

        // Top face
        addFace(
            [
                SIMD3(x0,y1,z0), SIMD3(x1,y1,z0),
                SIMD3(x1,y1,z1), SIMD3(x0,y1,z1)
            ],
            normal: SIMD3(0,1,0),
            color: green,
            to: &vertices
        )

        // Bottom face
        addFace(
            [
                SIMD3(x0,y0,z1), SIMD3(x1,y0,z1),
                SIMD3(x1,y0,z0), SIMD3(x0,y0,z0)
            ],
            normal: SIMD3(0,-1,0),
            color: dirt,
            to: &vertices
        )

        // Front face (+Z)
        addFace(
            [
                SIMD3(x0,y0,z1), SIMD3(x1,y0,z1),
                SIMD3(x1,y1,z1), SIMD3(x0,y1,z1)
            ],
            normal: SIMD3(0,0,1),
            color: sideGreen,
            to: &vertices
        )

        // Back face (-Z)
        addFace(
            [
                SIMD3(x1,y0,z0), SIMD3(x0,y0,z0),
                SIMD3(x0,y1,z0), SIMD3(x1,y1,z0)
            ],
            normal: SIMD3(0,0,-1),
            color: sideGreen,
            to: &vertices
        )

        // Right face (+X)
        addFace(
            [
                SIMD3(x1,y0,z1), SIMD3(x1,y0,z0),
                SIMD3(x1,y1,z0), SIMD3(x1,y1,z1)
            ],
            normal: SIMD3(1,0,0),
            color: dirt,
            to: &vertices
        )

        // Left face (-X)
        addFace(
            [
                SIMD3(x0,y0,z0), SIMD3(x0,y0,z1),
                SIMD3(x0,y1,z1), SIMD3(x0,y1,z0)
            ],
            normal: SIMD3(-1,0,0),
            color: dirt,
            to: &vertices
        )
    }

    private func addFace(
        _ corners: [SIMD3<Float>],
        normal: SIMD3<Float>,
        color: SIMD3<Float>,
        to vertices: inout [VoxelVertex]
    ) {
        let indices = [0, 1, 2, 0, 2, 3]

        for index in indices {
            vertices.append(
                VoxelVertex(
                    position: corners[index],
                    normal: normal,
                    color: color
                )
            )
        }
    }

    // MARK: - Pipeline

    private func buildPipeline() {
        guard let library = device.makeDefaultLibrary(),
              let vertex = library.makeFunction(name: "voxelVertex"),
              let fragment = library.makeFunction(name: "voxelFragment") else {
            fatalError("Voxel Metal shader functions are missing.")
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
            fatalError("Voxel pipeline creation failed: \(error)")
        }

        let depthDescriptor = MTLDepthStencilDescriptor()
        depthDescriptor.depthCompareFunction = .less
        depthDescriptor.isDepthWriteEnabled = true

        depthState = device.makeDepthStencilState(
            descriptor: depthDescriptor
        )
    }

    // MARK: - Camera

    private func updateCamera(deltaTime: Float) {
        let speed: Float = 5.0

        let yaw = input.yaw

        let forward = SIMD3<Float>(
            sin(yaw), 0, -cos(yaw)
        )

        let right = SIMD3<Float>(
            cos(yaw), 0, sin(yaw)
        )

        let movement = forward * input.moveY
            + right * input.moveX

        let length = simd_length(movement)

        if length > 1 {
            cameraPosition += (movement / length) * speed * deltaTime
        } else {
            cameraPosition += movement * speed * deltaTime
        }

        // Keep the camera above the terrain for this first prototype.
        cameraPosition.y = max(1.7, cameraPosition.y)
    }

    private func makeViewMatrix() -> simd_float4x4 {
        let yaw = input.yaw
        let pitch = input.pitch

        let forward = simd_normalize(
            SIMD3<Float>(
                sin(yaw) * cos(pitch),
                sin(pitch),
                -cos(yaw) * cos(pitch)
            )
        )

        let worldUp = SIMD3<Float>(0, 1, 0)
        let right = simd_normalize(simd_cross(forward, worldUp))
        let up = simd_cross(right, forward)

        return simd_float4x4(columns: (
            SIMD4<Float>(right.x, up.x, -forward.x, 0),
            SIMD4<Float>(right.y, up.y, -forward.y, 0),
            SIMD4<Float>(right.z, up.z, -forward.z, 0),
            SIMD4<Float>(
                -simd_dot(right, cameraPosition),
                -simd_dot(up, cameraPosition),
                simd_dot(forward, cameraPosition),
                1
            )
        ))
    }

    // MARK: - Frame Rendering

    func mtkView(
        _ view: MTKView,
        drawableSizeWillChange size: CGSize
    ) {}

    func draw(in view: MTKView) {
        guard let pipeline,
              let depthState,
              let vertexBuffer,
              let pass = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(
                descriptor: pass
              ) else {
            return
        }

        let now = CACurrentMediaTime()
        let deltaTime = Float(min(now - lastFrameTime, 0.05))
        lastFrameTime = now

        updateCamera(deltaTime: deltaTime)

        let size = view.drawableSize
        guard size.width > 0, size.height > 0 else {
            encoder.endEncoding()
            return
        }

        let aspect = Float(size.width / size.height)

        let projection = perspective(
            fov: 70 * (.pi / 180),
            aspect: aspect,
            near: 0.1,
            far: 150
        )

        let viewMatrix = makeViewMatrix()
        let mvp = projection * viewMatrix

        var uniforms = VoxelUniforms(
            mvp: mvp,
            lightDirection: SIMD4<Float>(-0.4, 0.8, 0.5, 0)
        )

        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.clearDepth = 1.0

        encoder.setRenderPipelineState(pipeline)
        encoder.setDepthStencilState(depthState)
        encoder.setVertexBuffer(vertexBuffer, offset: 0, index: 0)
        encoder.setVertexBytes(
            &uniforms,
            length: MemoryLayout<VoxelUniforms>.stride,
            index: 1
        )

        encoder.drawPrimitives(
            type: .triangle,
            vertexStart: 0,
            vertexCount: vertexCount
        )

        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}

// MARK: - Matrix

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
        SIMD4<Float>(x, 0, 0, 0),
        SIMD4<Float>(0, y, 0, 0),
        SIMD4<Float>(0, 0, z, -1),
        SIMD4<Float>(0, 0, z * near, 0)
    ))
}
