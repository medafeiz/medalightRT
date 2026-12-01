
import Foundation
import Metal
import MetalKit

final class TextureManager {

    private let device: MTLDevice
    private let loader: MTKTextureLoader

    private var textureCache: [String: MTLTexture] = [:]

    init(device: MTLDevice) {
        self.device = device
        self.loader = MTKTextureLoader(device: device)
    }

    // MARK: - Load Texture

    func loadTexture(
        named name: String
    ) -> MTLTexture? {

        if let cached = textureCache[name] {
            return cached
        }

        guard let url = ResourcePackManager.shared.textureURL(
            named: name
        ) else {
            return createFallbackTexture()
        }

        do {

            let texture = try loader.newTexture(
                URL: url,
                options: [
                    .SRGB: false,
                    .textureUsage: NSNumber(
                        value: MTLTextureUsage.shaderRead.rawValue
                    )
                ]
            )

            textureCache[name] = texture

            return texture

        } catch {

            print(
                "[TextureManager] Failed to load \(name): \(error)"
            )

            return createFallbackTexture()
        }
    }

    // MARK: - Block Textures

    func texture(for block: BlockType) -> MTLTexture? {

        switch block {

        case .air:
            return nil

        case .grass:
            return loadTexture(named: "grass")

        case .dirt:
            return loadTexture(named: "dirt")

        case .stone:
            return loadTexture(named: "stone")

        case .sand:
            return loadTexture(named: "sand")

        case .wood:
            return loadTexture(named: "wood")

        case .leaves:
            return loadTexture(named: "leaves")

        case .water:
            return loadTexture(named: "water")
        }
    }

    // MARK: - Fallback Texture

    private func createFallbackTexture() -> MTLTexture? {

        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: 2,
            height: 2,
            mipmapped: false
        )

        descriptor.usage = .shaderRead
        descriptor.storageMode = .shared

        guard let texture = device.makeTexture(
            descriptor: descriptor
        ) else {
            return nil
        }

        let pixels: [UInt8] = [
            255, 0, 255, 255,
            20, 20, 20, 255,

            20, 20, 20, 255,
            255, 0, 255, 255
        ]

        let region = MTLRegionMake2D(
            0,
            0,
            2,
            2
        )

        pixels.withUnsafeBytes { bytes in

            guard let pointer = bytes.baseAddress else {
                return
            }

            texture.replace(
                region: region,
                mipmapLevel: 0,
                withBytes: pointer,
                bytesPerRow: 8
            )
        }

        return texture
    }

    // MARK: - Cache Management

    func clearCache() {
        textureCache.removeAll()
    }

    func reloadTextures() {
        clearCache()
    }

    var cachedTextureCount: Int {
        textureCache.count
    }
}
