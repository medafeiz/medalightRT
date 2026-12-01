
import Foundation
import Metal
import simd

private struct OutlineVertex {
    var position: SIMD4<Float>
    var color: SIMD4<Float>
}

private struct OutlineUniforms {
    var viewProjection: simd_float4x4
}

final class BlockOutlineRenderer {

    private let device: MTLDevice
    private let pipelineState: MTLRenderPipelineState

    var lineWidth: Float = 2.0
    var outlineColor = SIMD4<Float>(1.0, 1.0, 1.0, 1.0)
    var expansion: Float = 0.002

    init?(
        device: MTLDevice,
        colorPixelFormat: MTLPixelFormat,
        depthPixelFormat: MTLPixelFormat
    ) {
        self.device = device

        let shaderSource = """
        #include <metal_stdlib>
        using namespace metal;

        struct OutlineVertex {
            float4 position;
            float4 color;
        };

        struct OutlineUniforms {
            float4x4 viewProjection;
        };

        struct OutlineOut {
            float4 position [[position]];
            float4 color;
        };

        vertex OutlineOut outlineVertex(
            const device OutlineVertex *vertices [[buffer(0)]],
            constant OutlineUniforms &uniforms [[buffer(1)]],
            uint id [[vertex_id]]
        ) {
            OutlineOut out;
            out.position = uniforms.viewProjection * vertices[id].position;
            out.color = vertices[id].color;
            return out;
        }

        fragment float4 outlineFragment(OutlineOut in [[stage_in]]) {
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
                    name: "outlineVertex"
                ),
                let fragmentFunction = library.makeFunction(
                    name: "outlineFragment"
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
                MemoryLayout<OutlineVertex>.stride

            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertexFunction
            descriptor.fragmentFunction = fragmentFunction
            descriptor.vertexDescriptor = vertexDescriptor

            descriptor.colorAttachments[0].pixelFormat =
                colorPixelFormat

            descriptor.depthAttachmentPixelFormat =
                depthPixelFormat

            descriptor.colorAttachments[0].isBlendingEnabled = true
            descriptor.colorAttachments[0].sourceRGBBlendFactor =
                .sourceAlpha
            descriptor.colorAttachments[0].destinationRGBBlendFactor =
                .oneMinusSourceAlpha

            pipelineState = try device.makeRenderPipelineState(
                descriptor: descriptor
            )

        } catch {
            print("BlockOutlineRenderer pipeline error: \(error)")
            return nil
        }
    }

    func render(
        encoder: MTLRenderCommandEncoder,
        block: BlockCoordinate?,
        viewProjection: simd_float4x4
    ) {
        guard let block = block else {
            return
        }

        let x = Float(block.x)
        let y = Float(block.y)
        let z = Float(block.z)

        let minX = x - expansion
        let minY = y - expansion
        let minZ = z - expansion

        let maxX = x + 1.0 + expansion
        let maxY = y + 1.0 + expansion
        let maxZ = z + 1.0 + expansion

        let corners: [SIMD3<Float>] = [
            SIMD3(minX, minY, minZ),
            SIMD3(maxX, minY, minZ),
            SIMD3(maxX, minY, maxZ),
            SIMD3(minX, minY, maxZ),

            SIMD3(minX, maxY, minZ),
            SIMD3(maxX, maxY, minZ),
            SIMD3(maxX, maxY, maxZ),
            SIMD3(minX, maxY, maxZ)
        ]

        let edges: [(Int, Int)] = [
            (0, 1), (1, 2), (2, 3), (3, 0),
            (4, 5), (5, 6), (6, 7), (7, 4),
            (0, 4), (1, 5), (2, 6), (3, 7)
        ]

        var vertices: [OutlineVertex] = []
        vertices.reserveCapacity(edges.count * 2)

        for edge in edges {
            let start = corners[edge.0]
            let end = corners[edge.1]

            vertices.append(
                OutlineVertex(
                    position: SIMD4(start.x, start.y, start.z, 1),
                    color: outlineColor
                )
            )

            vertices.append(
                OutlineVertex(
                    position: SIMD4(end.x, end.y, end.z, 1),
                    color: outlineColor
                )
            )
        }

        let bufferLength =
            vertices.count * MemoryLayout<OutlineVertex>.stride

        guard let vertexBuffer = device.makeBuffer(
            bytes: vertices,
            length: bufferLength,
            options: .storageModeShared
        ) else {
            return
        }

        var uniforms = OutlineUniforms(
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
            length: MemoryLayout<OutlineUniforms>.stride,
            index: 1
        )

        encoder.setTriangleFillMode(.fill)
        encoder.setLineWidth(lineWidth)

        encoder.drawPrimitives(
            type: .line,
            vertexStart: 0,
            vertexCount: vertices.count
        )
    }
}
