
import Foundation

// MARK: - Crash Recovery Manager

final class CrashRecoveryManager {

    static let shared = CrashRecoveryManager()

    private let defaults = UserDefaults.standard

    private let sessionKey = "MedalightRT.Session.Active"
    private let crashKey = "MedalightRT.Session.CrashDetected"
    private let recoveryKey = "MedalightRT.Session.RecoveryPending"
    private let crashCountKey = "MedalightRT.Session.CrashCount"
    private let lastCrashKey = "MedalightRT.Session.LastCrashDate"

    private init() {}

    // MARK: - Session Startup

    func beginSession() {

        let previousSessionWasActive =
            defaults.bool(forKey: sessionKey)

        if previousSessionWasActive {

            registerCrash()

            defaults.set(
                true,
                forKey: recoveryKey
            )
        }

        defaults.set(
            true,
            forKey: sessionKey
        )

        defaults.set(
            false,
            forKey: crashKey
        )
    }

    // MARK: - Session End

    func endSession() {

        defaults.set(
            false,
            forKey: sessionKey
        )
    }

    // MARK: - Crash Registration

    private func registerCrash() {

        let count = defaults.integer(
            forKey: crashCountKey
        )

        defaults.set(
            count + 1,
            forKey: crashCountKey
        )

        defaults.set(
            Date(),
            forKey: lastCrashKey
        )

        defaults.set(
            true,
            forKey: crashKey
        )
    }

    // MARK: - Recovery Status

    var recoveryPending: Bool {

        defaults.bool(
            forKey: recoveryKey
        )
    }

    var crashDetected: Bool {

        defaults.bool(
            forKey: crashKey
        )
    }

    var crashCount: Int {

        defaults.integer(
            forKey: crashCountKey
        )
    }

    var lastCrashDate: Date? {

        defaults.object(
            forKey: lastCrashKey
        ) as? Date
    }

    // MARK: - Recovery Completion

    func completeRecovery() {

        defaults.set(
            false,
            forKey: recoveryKey
        )

        defaults.set(
            false,
            forKey: crashKey
        )
    }

    // MARK: - Safe Graphics Recovery

    func applySafeGraphicsSettings() {

        GraphicsSettingsManager.shared.reset()

        GraphicsSettingsManager.shared.applyPreset(
            .low
        )
    }

    // MARK: - Reset Diagnostics

    func resetCrashHistory() {

        defaults.removeObject(
            forKey: crashCountKey
        )

        defaults.removeObject(
            forKey: lastCrashKey
        )

        defaults.set(
            false,
            forKey: crashKey
        )

        defaults.set(
            false,
            forKey: recoveryKey
        )
    }
}
