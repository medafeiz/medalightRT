
import Foundation

// MARK: - Resource Pack Model

struct ResourcePack: Identifiable, Codable, Equatable {

    let id: String
    let name: String
    let version: String
    let author: String
    let description: String

    let folderName: String

    var folderURL: URL

    var isBuiltIn: Bool
}

// MARK: - Resource Pack Manager

final class ResourcePackManager {

    static let shared = ResourcePackManager()

    private let selectedPackKey =
        "MedalightRT.SelectedResourcePack"

    private(set) var availablePacks: [ResourcePack] = []

    private(set) var selectedPackID: String = "default"

    private init() {

        loadSelectedPackID()
        scanResourcePacks()
    }

    // MARK: - Directories

    private var resourcePacksDirectory: URL {

        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        return documents.appendingPathComponent(
            "ResourcePacks",
            isDirectory: true
        )
    }

    // MARK: - Scan Packs

    func scanResourcePacks() {

        availablePacks.removeAll()

        createResourcePackDirectory()

        let defaultPack = ResourcePack(
            id: "default",
            name: "Medalight Default",
            version: "1.0",
            author: "MedalightRT",
            description: "Original MedalightRT textures",
            folderName: "Default",
            folderURL: resourcePacksDirectory,
            isBuiltIn: true
        )

        availablePacks.append(defaultPack)

        guard let folders = try? FileManager.default.contentsOfDirectory(
            at: resourcePacksDirectory,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else {
            return
        }

        for folder in folders {

            guard
                let isDirectory = try? folder.resourceValues(
                    forKeys: [.isDirectoryKey]
                ).isDirectory,
                isDirectory == true
            else {
                continue
            }

            guard folder.lastPathComponent != "Default" else {
                continue
            }

            if let pack = loadPackMetadata(from: folder) {
                availablePacks.append(pack)
            }
        }

        if !availablePacks.contains(
            where: { $0.id == selectedPackID }
        ) {
            selectPack("default")
        }
    }

    // MARK: - Metadata

    private func loadPackMetadata(
        from folder: URL
    ) -> ResourcePack? {

        let metadataURL = folder.appendingPathComponent(
            "pack.json"
        )

        guard
            let data = try? Data(contentsOf: metadataURL),
            let metadata = try? JSONDecoder().decode(
                ResourcePackMetadata.self,
                from: data
            )
        else {
            return nil
        }

        guard
            !metadata.id.isEmpty,
            !metadata.name.isEmpty
        else {
            return nil
        }

        return ResourcePack(
            id: metadata.id,
            name: metadata.name,
            version: metadata.version,
            author: metadata.author,
            description: metadata.description,
            folderName: folder.lastPathComponent,
            folderURL: folder,
            isBuiltIn: false
        )
    }

    // MARK: - Select Pack

    @discardableResult
    func selectPack(_ id: String) -> Bool {

        guard availablePacks.contains(
            where: { $0.id == id }
        ) else {
            return false
        }

        selectedPackID = id

        UserDefaults.standard.set(
            id,
            forKey: selectedPackKey
        )

        return true
    }

    // MARK: - Selected Pack

    var selectedPack: ResourcePack? {

        availablePacks.first {
            $0.id == selectedPackID
        }
    }

    // MARK: - Load Texture

    func textureURL(
        named textureName: String
    ) -> URL? {

        guard let pack = selectedPack else {
            return nil
        }

        let textureDirectory = pack.folderURL
            .appendingPathComponent(
                "Textures",
                isDirectory: true
            )

        let textureURL = textureDirectory
            .appendingPathComponent(textureName)
            .appendingPathExtension("png")

        guard FileManager.default.fileExists(
            atPath: textureURL.path
        ) else {
            return nil
        }

        return textureURL
    }

    // MARK: - Directory Creation

    private func createResourcePackDirectory() {

        try? FileManager.default.createDirectory(
            at: resourcePacksDirectory,
            withIntermediateDirectories: true
        )
    }

    // MARK: - Load Selection

    private func loadSelectedPackID() {

        selectedPackID = UserDefaults.standard.string(
            forKey: selectedPackKey
        ) ?? "default"
    }

    // MARK: - Reset

    func resetSelection() {
        selectPack("default")
    }
}

// MARK: - Resource Pack Metadata

private struct ResourcePackMetadata: Codable {

    var id: String

    var name: String

    var version: String = "1.0"

    var author: String = "Unknown"

    var description: String = ""
}
