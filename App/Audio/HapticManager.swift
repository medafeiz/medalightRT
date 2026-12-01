
import UIKit

// MARK: - Haptic Type

enum GameHaptic {

    case light
    case medium
    case heavy

    case selection
    case success
    case warning
    case error

    case blockBreak
    case blockPlace
    case jump
    case land
}

// MARK: - Haptic Manager

final class HapticManager {

    static let shared = HapticManager()

    private let feedbackQueue = DispatchQueue(
        label: "com.medalightrt.haptics",
        qos: .userInitiated
    )

    private var isEnabled = true
    private var intensity: CGFloat = 1.0

    private init() {}

    // MARK: - Settings

    func setEnabled(_ enabled: Bool) {
        feedbackQueue.async { [weak self] in
            self?.isEnabled = enabled
        }
    }

    func setIntensity(_ value: CGFloat) {

        let clampedValue = min(
            max(value, 0),
            1
        )

        feedbackQueue.async { [weak self] in
            self?.intensity = clampedValue
        }
    }

    // MARK: - Play Haptic

    func play(_ haptic: GameHaptic) {

        feedbackQueue.async { [weak self] in

            guard
                let self,
                self.isEnabled,
                self.intensity > 0
            else {
                return
            }

            DispatchQueue.main.async {
                self.perform(haptic)
            }
        }
    }

    // MARK: - Feedback Implementation

    private func perform(_ haptic: GameHaptic) {

        switch haptic {

        case .light:
            impact(
                style: .light,
                intensity: intensity
            )

        case .medium:
            impact(
                style: .medium,
                intensity: intensity
            )

        case .heavy:
            impact(
                style: .heavy,
                intensity: intensity
            )

        case .selection:
            let generator = UISelectionFeedbackGenerator()
            generator.prepare()
            generator.selectionChanged()

        case .success:
            notification(.success)

        case .warning:
            notification(.warning)

        case .error:
            notification(.error)

        case .blockBreak:
            impact(
                style: .medium,
                intensity: intensity * 0.85
            )

        case .blockPlace:
            impact(
                style: .light,
                intensity: intensity * 0.65
            )

        case .jump:
            impact(
                style: .light,
                intensity: intensity * 0.75
            )

        case .land:
            impact(
                style: .heavy,
                intensity: intensity
            )
        }
    }

    // MARK: - Impact

    private func impact(
        style: UIImpactFeedbackGenerator.FeedbackStyle,
        intensity: CGFloat
    ) {

        let generator = UIImpactFeedbackGenerator(
            style: style
        )

        generator.prepare()

        generator.impactOccurred(
            intensity: min(max(intensity, 0), 1)
        )
    }

    // MARK: - Notification

    private func notification(
        _ type: UINotificationFeedbackGenerator.FeedbackType
    ) {

        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }
}
