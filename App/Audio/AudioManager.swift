
import Foundation
import AVFoundation

// MARK: - Audio Category

enum GameSound: String, CaseIterable {

    case blockBreak
    case blockPlace
    case footstep
    case jump
    case land
    case water
    case buttonClick
    case worldAmbient
}

// MARK: - Audio Manager

final class AudioManager {

    static let shared = AudioManager()

    private var soundPlayers: [GameSound: AVAudioPlayer] = [:]
    private var ambientPlayer: AVAudioPlayer?

    private let audioQueue = DispatchQueue(
        label: "com.medalightrt.audio"
    )

    private(set) var soundVolume: Float = 0.8
    private(set) var musicVolume: Float = 0.5
    private(set) var isMuted = false

    private init() {
        configureAudioSession()
    }

    // MARK: - Audio Session

    private func configureAudioSession() {

        do {

            let session = AVAudioSession.sharedInstance()

            try session.setCategory(
                .ambient,
                mode: .default,
                options: [.mixWithOthers]
            )

            try session.setActive(true)

        } catch {

            DiagnosticLogger.shared.error(
                "Audio session configuration failed: \(error)",
                category: "Audio"
            )
        }
    }

    // MARK: - Load Sound

    func loadSound(
        _ sound: GameSound,
        fileName: String,
        fileExtension: String = "wav"
    ) {

        guard let url = Bundle.main.url(
            forResource: fileName,
            withExtension: fileExtension
        ) else {

            DiagnosticLogger.shared.warning(
                "Audio file not found: \(fileName).\(fileExtension)",
                category: "Audio"
            )

            return
        }

        audioQueue.async { [weak self] in

            guard let self else {
                return
            }

            do {

                let player = try AVAudioPlayer(
                    contentsOf: url
                )

                player.prepareToPlay()
                player.volume = self.isMuted
                    ? 0
                    : self.soundVolume

                self.soundPlayers[sound] = player

            } catch {

                DiagnosticLogger.shared.error(
                    "Failed to load sound \(fileName): \(error)",
                    category: "Audio"
                )
            }
        }
    }

    // MARK: - Play Sound

    func play(_ sound: GameSound) {

        audioQueue.async { [weak self] in

            guard
                let self,
                !self.isMuted,
                let player = self.soundPlayers[sound]
            else {
                return
            }

            player.currentTime = 0
            player.volume = self.soundVolume
            player.play()
        }
    }

    // MARK: - Ambient Music

    func loadAmbient(
        fileName: String,
        fileExtension: String = "mp3"
    ) {

        guard let url = Bundle.main.url(
            forResource: fileName,
            withExtension: fileExtension
        ) else {

            DiagnosticLogger.shared.warning(
                "Ambient audio not found: \(fileName)",
                category: "Audio"
            )

            return
        }

        audioQueue.async { [weak self] in

            guard let self else {
                return
            }

            do {

                let player = try AVAudioPlayer(
                    contentsOf: url
                )

                player.numberOfLoops = -1
                player.volume = self.isMuted
                    ? 0
                    : self.musicVolume

                player.prepareToPlay()

                self.ambientPlayer = player

            } catch {

                DiagnosticLogger.shared.error(
                    "Failed to load ambient audio: \(error)",
                    category: "Audio"
                )
            }
        }
    }

    func playAmbient() {

        audioQueue.async { [weak self] in

            guard
                let self,
                !self.isMuted
            else {
                return
            }

            self.ambientPlayer?.play()
        }
    }

    func stopAmbient() {

        audioQueue.async { [weak self] in
            self?.ambientPlayer?.stop()
        }
    }

    // MARK: - Volume

    func setSoundVolume(_ volume: Float) {

        let value = min(
            max(volume, 0),
            1
        )

        audioQueue.async { [weak self] in

            guard let self else {
                return
            }

            self.soundVolume = value

            for player in self.soundPlayers.values {
                player.volume = self.isMuted ? 0 : value
            }
        }
    }

    func setMusicVolume(_ volume: Float) {

        let value = min(
            max(volume, 0),
            1
        )

        audioQueue.async { [weak self] in

            guard let self else {
                return
            }

            self.musicVolume = value

            self.ambientPlayer?.volume =
                self.isMuted ? 0 : value
        }
    }

    // MARK: - Mute

    func setMuted(_ muted: Bool) {

        audioQueue.async { [weak self] in

            guard let self else {
                return
            }

            self.isMuted = muted

            let soundValue: Float =
                muted ? 0 : self.soundVolume

            let musicValue: Float =
                muted ? 0 : self.musicVolume

            for player in self.soundPlayers.values {
                player.volume = soundValue
            }

            self.ambientPlayer?.volume = musicValue

            if muted {
                self.ambientPlayer?.pause()
            }
        }
    }

    // MARK: - Cleanup

    func stopAll() {

        audioQueue.async { [weak self] in

            guard let self else {
                return
            }

            for player in self.soundPlayers.values {
                player.stop()
            }

            self.ambientPlayer?.stop()
        }
    }
}
