
import Foundation
import Metal
import simd

final class SkyRenderer {

    private let device: MTLDevice
    private let pipelineState: MTLRenderPipelineState

    private var vertexBuffer: MTLBuffer?

    private struct SkyVertex {
        var position: SIMD2<Float>
    }

    init?(device: MTLDevice, pixelFormat: MTLPixelFormat) {

        self.device = device

        let vertices: [SkyVertex] = [
            SkyVertex(position: SIMD2(-1, -1)),
            SkyVertex(position: SIMD2( 1, -1)),
            SkyVertex(position: SIMD2(-1,  1)),

            SkyVertex(position: SIMD2( 1, -1)),
            SkyVertex(position: SIMD2( 1,  1)),
            SkyVertex(position: SIMD2(-1,  1))
        ]

        guard let buffer = device.makeBuffer(
            bytes: vertices,
            length: MemoryLayout<SkyVertex>.stride * vertices.count,
            options: .storageModeShared
        ) else {
            return nil
        }

        vertexBuffer = buffer

        let shaderSource = """
        #include <metal_stdlib>
        using namespace metal;

        struct SkyVertex {
            float2 position;
        };

        struct SkyOutput {
            float4 position [[position]];
        };

        struct SkyUniforms {
            float3 skyColor;
        };

        vertex SkyOutput skyVertex(
            uint vertexID [[vertex_id]],
            const device SkyVertex *vertices [[buffer(0)]]
        ) {
            SkyOutput out;
            out.position = float4(vertices[vertexID].position, 0.999, 1.0);
            return out;
        }

        fragment float4 skyFragment(
            SkyOutput in [[stage_in]],
            constant SkyUniforms &uniforms [[buffer(1)]]
        ) {
            return float4(uniforms.skyColor, 1.0);
        }
        """

        do {
            let library = try device.makeLibrary(
                source: shaderSource,
                options: nil
            )

            guard
                let vertexFunction = library.makeFunction(name: "skyVertex"),
                let fragmentFunction = library.makeFunction(name: "skyFragment")
            else {
                return nil
            }

            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertexFunction
            descriptor.fragmentFunction = fragmentFunction
            descriptor.colorAttachments[0].pixelFormat = pixelFormat

            pipelineState = try device.makeRenderPipelineState(
                descriptor: descriptor
            )

        } catch {
            return nil
        }
    }

    func draw(
        encoder: MTLRenderCommandEncoder,
        lighting: WorldLighting
    ) {

        guard let vertexBuffer else {
            return
        }

        struct SkyUniforms {
            var skyColor: SIMD3<Float>
        }

        var uniforms = SkyUniforms(
            skyColor: lighting.skyColor
        )

        encoder.setRenderPipelineState(pipelineState)

        encoder.setVertexBuffer(
            vertexBuffer,
            offset: 0,
            index: 0
        )

        encoder.setFragmentBytes(
            &uniforms,
            length: MemoryLayout<SkyUniforms>.stride,
            index: 1
        )

        encoder.drawPrimitives(
            type: .triangle,
            vertexStart: 0,
            vertexCount: 6
        )
    }
}
