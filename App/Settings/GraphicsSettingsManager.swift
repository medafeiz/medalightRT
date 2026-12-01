
import Foundation

final class GraphicsSettingsManager {

    static let shared = GraphicsSettingsManager()

    private let storageKey = "MedalightRT.GraphicsSettings"

    private(set) var settings: GraphicsSettings

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {
        settings = Self.loadSettings(
            key: storageKey,
            decoder: JSONDecoder()
        )
    }

    // MARK: - Save

    @discardableResult
    func save() -> Bool {

        do {
            let data = try encoder.encode(settings)

            UserDefaults.standard.set(
                data,
                forKey: storageKey
            )

            return true

        } catch {
            print(
                "[GraphicsSettings] Save failed: \(error)"
            )

            return false
        }
    }

    // MARK: - Load

    func reload() {

        settings = Self.loadSettings(
            key: storageKey,
            decoder: decoder
        )
    }

    private static func loadSettings(
        key: String,
        decoder: JSONDecoder
    ) -> GraphicsSettings {

        guard let data = UserDefaults.standard.data(
            forKey: key
        ) else {
            return .default
        }

        do {
            return try decoder.decode(
                GraphicsSettings.self,
                from: data
            )

        } catch {
            print(
                "[GraphicsSettings] Load failed: \(error)"
            )

            return .default
        }
    }

    // MARK: - Update

    func update(
        _ changes: (inout GraphicsSettings) -> Void
    ) {

        changes(&settings)

        settings.preset = .custom

        _ = save()
    }

    // MARK: - Preset

    func applyPreset(_ preset: GraphicsPreset) {

        settings.apply(preset)

        _ = save()
    }

    // MARK: - Reset

    func reset() {

        settings = .default

        _ = save()
    }
}
