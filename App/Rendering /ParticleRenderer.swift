
import Foundation
import Metal
import simd

private struct ParticleVertex {
    var position: SIMD4<Float>
    var color: SIMD4<Float>
}

private struct ParticleUniforms {
    var viewProjection: simd_float4x4
}

final class ParticleRenderer {

    private let device: MTLDevice
    private let pipelineState: MTLRenderPipelineState

    init?(
        device: MTLDevice,
        colorPixelFormat: MTLPixelFormat,
        depthPixelFormat: MTLPixelFormat
    ) {
        self.device = device

        let shaderSource = """
        #include <metal_stdlib>
        using namespace metal;

        struct ParticleVertex {
            float4 position;
            float4 color;
        };

        struct ParticleOut {
            float4 position [[position]];
            float4 color;
        };

        struct ParticleUniforms {
            float4x4 viewProjection;
        };

        vertex ParticleOut particleVertex(
            const device ParticleVertex *vertices [[buffer(0)]],
            constant ParticleUniforms &uniforms [[buffer(1)]],
            uint id [[vertex_id]]
        ) {
            ParticleOut out;
            out.position = uniforms.viewProjection * vertices[id].position;
            out.color = vertices[id].color;
            return out;
        }

        fragment float4 particleFragment(ParticleOut in [[stage_in]]) {
            return in.color;
        }
        """

        do {
            let library = try device.makeLibrary(
                source: shaderSource,
                options: nil
            )

            guard
                let vertexFunction = library.makeFunction(
                    name: "particleVertex"
                ),
                let fragmentFunction = library.makeFunction(
                    name: "particleFragment"
                )
            else {
                return nil
            }

            let vertexDescriptor = MTLVertexDescriptor()

            vertexDescriptor.attributes[0].format = .float4
            vertexDescriptor.attributes[0].offset = 0
            vertexDescriptor.attributes[0].bufferIndex = 0

            vertexDescriptor.attributes[1].format = .float4
            vertexDescriptor.attributes[1].offset =
                MemoryLayout<SIMD4<Float>>.stride
            vertexDescriptor.attributes[1].bufferIndex = 0

            vertexDescriptor.layouts[0].stride =
                MemoryLayout<ParticleVertex>.stride
            vertexDescriptor.layouts[0].stepFunction = .perVertex

            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertexFunction
            descriptor.fragmentFunction = fragmentFunction
            descriptor.vertexDescriptor = vertexDescriptor

            descriptor.colorAttachments[0].pixelFormat =
                colorPixelFormat

            descriptor.colorAttachments[0].isBlendingEnabled = true
            descriptor.colorAttachments[0].rgbBlendOperation = .add
            descriptor.colorAttachments[0].alphaBlendOperation = .add

            descriptor.colorAttachments[0].sourceRGBBlendFactor =
                .sourceAlpha
            descriptor.colorAttachments[0].destinationRGBBlendFactor =
                .oneMinusSourceAlpha

            descriptor.colorAttachments[0].sourceAlphaBlendFactor =
                .one
            descriptor.colorAttachments[0].destinationAlphaBlendFactor =
                .oneMinusSourceAlpha

            descriptor.depthAttachmentPixelFormat = depthPixelFormat

            pipelineState = try device.makeRenderPipelineState(
                descriptor: descriptor
            )

        } catch {
            print("ParticleRenderer pipeline error: \(error)")
            return nil
        }
    }

    func render(
        encoder: MTLRenderCommandEncoder,
        particles: [GameParticle],
        viewProjection: simd_float4x4,
        cameraRight: SIMD3<Float>,
        cameraUp: SIMD3<Float>
    ) {
        guard !particles.isEmpty else {
            return
        }

        let right = simd_normalize(cameraRight)
        let up = simd_normalize(cameraUp)

        var vertices: [ParticleVertex] = []
        vertices.reserveCapacity(particles.count * 6)

        for particle in particles {

            guard particle.alpha > 0 else {
                continue
            }

            let halfWidth = max(particle.size * 0.5, 0.001)

            var halfHeight = halfWidth

            switch particle.type {
            case .rain:
                halfHeight = halfWidth * 8.0

            default:
                break
            }

            let center = particle.position

            let bottomLeft =
                center - right * halfWidth - up * halfHeight

            let bottomRight =
                center + right * halfWidth - up * halfHeight

            let topRight =
                center + right * halfWidth + up * halfHeight

            let topLeft =
                center - right * halfWidth + up * halfHeight

            let color = SIMD4<Float>(
                particle.color.x,
                particle.color.y,
                particle.color.z,
                particle.color.w * particle.alpha
            )

            func makeVertex(_ position: SIMD3<Float>) -> ParticleVertex {
                ParticleVertex(
                    position: SIMD4<Float>(
                        position.x,
                        position.y,
                        position.z,
                        1.0
                    ),
                    color: color
                )
            }

            vertices.append(makeVertex(bottomLeft))
            vertices.append(makeVertex(bottomRight))
            vertices.append(makeVertex(topRight))

            vertices.append(makeVertex(bottomLeft))
            vertices.append(makeVertex(topRight))
            vertices.append(makeVertex(topLeft))
        }

        guard !vertices.isEmpty else {
            return
        }

        let bufferLength =
            vertices.count * MemoryLayout<ParticleVertex>.stride

        guard let vertexBuffer = device.makeBuffer(
            bytes: vertices,
            length: bufferLength,
            options: .storageModeShared
        ) else {
            return
        }

        var uniforms = ParticleUniforms(
            viewProjection: viewProjection
        )

        encoder.setRenderPipelineState(pipelineState)

        encoder.setVertexBuffer(
            vertexBuffer,
            offset: 0,
            index: 0
        )

        encoder.setVertexBytes(
            &uniforms,
            length: MemoryLayout<ParticleUniforms>.stride,
            index: 1
        )

        encoder.drawPrimitives(
            type: .triangle,
            vertexStart: 0,
            vertexCount: vertices.count
        )
    }
}
