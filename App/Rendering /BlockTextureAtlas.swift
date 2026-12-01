
import Foundation
import Metal
import MetalKit
import UIKit

// MARK: - Atlas Region

struct BlockAtlasRegion {

    let u: Float
    let v: Float
    let width: Float
    let height: Float

    var minUV: SIMD2<Float> {
        SIMD2<Float>(u, v)
    }

    var maxUV: SIMD2<Float> {
        SIMD2<Float>(
            u + width,
            v + height
        )
    }
}

// MARK: - Block Texture Atlas

final class BlockTextureAtlas {

    private let device: MTLDevice
    private let loader: MTKTextureLoader

    private(set) var texture: MTLTexture?

    private(set) var regions: [BlockType: BlockAtlasRegion] = [:]

    private let columns = 4
    private let rows = 2
    private let tileSize = 64

    private var atlasSize: Int {
        columns * tileSize
    }

    init(device: MTLDevice) {
        self.device = device
        self.loader = MTKTextureLoader(device: device)
    }

    // MARK: - Build Atlas

    @discardableResult
    func build() -> Bool {

        let width = columns * tileSize
        let height = rows * tileSize

        let colorSpace = CGColorSpaceCreateDeviceRGB()

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return false
        }

        context.setFillColor(
            UIColor.magenta.cgColor
        )

        context.fill(
            CGRect(
                x: 0,
                y: 0,
                width: width,
                height: height
            )
        )

        let blockTypes: [BlockType] = [
            .grass,
            .dirt,
            .stone,
            .sand,
            .wood,
            .leaves,
            .water
        ]

        regions.removeAll()

        for (index, block) in blockTypes.enumerated() {

            let column = index % columns
            let row = index / columns

            let x = column * tileSize
            let y = row * tileSize

            drawTexture(
                for: block,
                in: context,
                rect: CGRect(
                    x: x,
                    y: y,
                    width: tileSize,
                    height: tileSize
                )
            )

            let region = BlockAtlasRegion(
                u: Float(x) / Float(width),
                v: Float(y) / Float(height),
                width: Float(tileSize) / Float(width),
                height: Float(tileSize) / Float(height)
            )

            regions[block] = region
        }

        guard let image = context.makeImage() else {
            return false
        }

        do {

            texture = try loader.newTexture(
                cgImage: image,
                options: [
                    .SRGB: false,
                    .textureUsage: NSNumber(
                        value: MTLTextureUsage.shaderRead.rawValue
                    )
                ]
            )

            return texture != nil

        } catch {

            print(
                "[BlockTextureAtlas] Build failed: \(error)"
            )

            texture = nil
            return false
        }
    }

    // MARK: - Draw Individual Texture

    private func drawTexture(
        for block: BlockType,
        in context: CGContext,
        rect: CGRect
    ) {

        guard
            let url = ResourcePackManager.shared.textureURL(
                named: textureName(for: block)
            ),
            let image = UIImage(contentsOfFile: url.path),
            let cgImage = image.cgImage
        else {

            drawFallback(
                for: block,
                in: context,
                rect: rect
            )

            return
        }

        context.draw(
            cgImage,
            in: rect
        )
    }

    // MARK: - Fallback Textures

    private func drawFallback(
        for block: BlockType,
        in context: CGContext,
        rect: CGRect
    ) {

        let color: UIColor

        switch block {

        case .air:
            color = .clear

        case .grass:
            color = UIColor(
                red: 0.25,
                green: 0.65,
                blue: 0.18,
                alpha: 1
            )

        case .dirt:
            color = UIColor(
                red: 0.42,
                green: 0.25,
                blue: 0.12,
                alpha: 1
            )

        case .stone:
            color = UIColor(
                red: 0.48,
                green: 0.48,
                blue: 0.48,
                alpha: 1
            )

        case .sand:
            color = UIColor(
                red: 0.83,
                green: 0.76,
                blue: 0.53,
                alpha: 1
            )

        case .wood:
            color = UIColor(
                red: 0.42,
                green: 0.27,
                blue: 0.13,
                alpha: 1
            )

        case .leaves:
            color = UIColor(
                red: 0.12,
                green: 0.43,
                blue: 0.12,
                alpha: 1
            )

        case .water:
            color = UIColor(
                red: 0.08,
                green: 0.35,
                blue: 0.72,
                alpha: 1
            )
        }

        context.setFillColor(color.cgColor)
        context.fill(rect)
    }

    // MARK: - Texture Names

    private func textureName(
        for block: BlockType
    ) -> String {

        switch block {
        case .grass: return "grass"
        case .dirt: return "dirt"
        case .stone: return "stone"
        case .sand: return "sand"
        case .wood: return "wood"
        case .leaves: return "leaves"
        case .water: return "water"
        case .air: return "air"
        }
    }

    // MARK: - Access

    func region(
        for block: BlockType
    ) -> BlockAtlasRegion? {

        regions[block]
    }

    func clear() {
        texture = nil
        regions.removeAll()
    }
}
