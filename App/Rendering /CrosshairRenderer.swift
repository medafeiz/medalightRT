
import Foundation
import Metal
import simd

private struct CrosshairVertex {
    var position: SIMD2<Float>
    var color: SIMD4<Float>
}

final class CrosshairRenderer {

    private let device: MTLDevice
    private let pipelineState: MTLRenderPipelineState

    var color = SIMD4<Float>(1, 1, 1, 1)
    var size: Float = 10
    var thickness: Float = 2
    var gap: Float = 3

    init?(device: MTLDevice, colorPixelFormat: MTLPixelFormat) {
        self.device = device

        let shaderSource = """
        #include <metal_stdlib>
        using namespace metal;

        struct CrosshairVertex {
            float2 position;
            float4 color;
        };

        struct CrosshairOut {
            float4 position [[position]];
            float4 color;
        };

        vertex CrosshairOut crosshairVertex(
            const device CrosshairVertex *vertices [[buffer(0)]],
            uint id [[vertex_id]]
        ) {
            CrosshairOut out;

            out.position = float4(
                vertices[id].position,
                0.0,
                1.0
            );

            out.color = vertices[id].color;
            return out;
        }

        fragment float4 crosshairFragment(CrosshairOut in [[stage_in]]) {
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
                    name: "crosshairVertex"
                ),
                let fragmentFunction = library.makeFunction(
                    name: "crosshairFragment"
                )
            else {
                return nil
            }

            let vertexDescriptor = MTLVertexDescriptor()

            vertexDescriptor.attributes[0].format = .float2
            vertexDescriptor.attributes[0].offset = 0
            vertexDescriptor.attributes[0].bufferIndex = 0

            vertexDescriptor.attributes[1].format = .float4
            vertexDescriptor.attributes[1].offset =
                MemoryLayout<SIMD2<Float>>.stride
            vertexDescriptor.attributes[1].bufferIndex = 0

            vertexDescriptor.layouts[0].stride =
                MemoryLayout<CrosshairVertex>.stride

            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertexFunction
            descriptor.fragmentFunction = fragmentFunction
            descriptor.vertexDescriptor = vertexDescriptor

            descriptor.colorAttachments[0].pixelFormat =
                colorPixelFormat

            descriptor.colorAttachments[0].isBlendingEnabled = true
            descriptor.colorAttachments[0].sourceRGBBlendFactor =
                .sourceAlpha
            descriptor.colorAttachments[0].destinationRGBBlendFactor =
                .oneMinusSourceAlpha

            pipelineState = try device.makeRenderPipelineState(
                descriptor: descriptor
            )

        } catch {
            print("CrosshairRenderer pipeline error: \(error)")
            return nil
        }
    }

    func render(
        encoder: MTLRenderCommandEncoder,
        viewportSize: SIMD2<Float>
    ) {
        guard viewportSize.x > 0, viewportSize.y > 0 else {
            return
        }

        let centerX = viewportSize.x * 0.5
        let centerY = viewportSize.y * 0.5

        let halfThickness = max(thickness, 0.5) * 0.5
        let innerGap = max(gap, 0)
        let outerSize = max(size, 1)

        var vertices: [CrosshairVertex] = []

        func addRectangle(
            minX: Float,
            minY: Float,
            maxX: Float,
            maxY: Float
        ) {
            let points: [SIMD2<Float>] = [
                SIMD2(minX, minY),
                SIMD2(maxX, minY),
                SIMD2(maxX, maxY),

                SIMD2(minX, minY),
                SIMD2(maxX, maxY),
                SIMD2(minX, maxY)
            ]

            for point in points {
                let ndcX = (point.x / viewportSize.x) * 2 - 1
                let ndcY = 1 - (point.y / viewportSize.y) * 2

                vertices.append(
                    CrosshairVertex(
                        position: SIMD2(ndcX, ndcY),
                        color: color
                    )
                )
            }
        }

        // Garisan kiri
        addRectangle(
            minX: centerX - outerSize,
            minY: centerY - halfThickness,
            maxX: centerX - innerGap,
            maxY: centerY + halfThickness
        )

        // Garisan kanan
        addRectangle(
            minX: centerX + innerGap,
            minY: centerY - halfThickness,
            maxX: centerX + outerSize,
            maxY: centerY + halfThickness
        )

        // Garisan atas
        addRectangle(
            minX: centerX - halfThickness,
            minY: centerY - outerSize,
            maxX: centerX + halfThickness,
            maxY: centerY - innerGap
        )

        // Garisan bawah
        addRectangle(
            minX: centerX - halfThickness,
            minY: centerY + innerGap,
            maxX: centerX + halfThickness,
            maxY: centerY + outerSize
        )

        guard !vertices.isEmpty else {
            return
        }

        let bufferLength =
            vertices.count * MemoryLayout<CrosshairVertex>.stride

        guard let vertexBuffer = device.makeBuffer(
            bytes: vertices,
            length: bufferLength,
            options: .storageModeShared
        ) else {
            return
        }

        encoder.setRenderPipelineState(pipelineState)

        encoder.setVertexBuffer(
            vertexBuffer,
            offset: 0,
            index: 0
        )

        encoder.drawPrimitives(
            type: .triangle,
            vertexStart: 0,
            vertexCount: vertices.count
        )
    }
}
