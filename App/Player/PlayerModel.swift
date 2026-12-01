
import Foundation
import simd

// MARK: - Player State

struct PlayerState {

    var position: SIMD3<Float>
    var velocity: SIMD3<Float>

    /// Horizontal camera rotation.
    var yaw: Float

    /// Vertical camera rotation.
    var pitch: Float

    var isGrounded: Bool
    var isFlying: Bool

    init(
        position: SIMD3<Float> = SIMD3<Float>(16, 2.7, 39),
        yaw: Float = 0,
        pitch: Float = -0.18
    ) {
        self.position = position
        self.velocity = .zero

        self.yaw = yaw
        self.pitch = pitch

        self.isGrounded = false
        self.isFlying = true
    }

    var forwardDirection: SIMD3<Float> {
        simd_normalize(
            SIMD3<Float>(
                sin(yaw) * cos(pitch),
                sin(pitch),
                -cos(yaw) * cos(pitch)
            )
        )
    }

    var horizontalForward: SIMD3<Float> {
        SIMD3<Float>(
            sin(yaw),
            0,
            -cos(yaw)
        )
    }

    var rightDirection: SIMD3<Float> {
        SIMD3<Float>(
            cos(yaw),
            0,
            sin(yaw)
        )
    }
}

// MARK: - Player Settings

struct PlayerMovementSettings {

    var walkingSpeed: Float = 5.0
    var flyingSpeed: Float = 8.0

    var jumpStrength: Float = 7.0
    var gravity: Float = 20.0

    var minimumHeight: Float = 0.1

    var maximumPitch: Float = 0.65
    var minimumPitch: Float = -1.2
}

// MARK: - Player Controller

/// Handles player movement independently from rendering.
final class PlayerController {

    private(set) var state: PlayerState

    var settings: PlayerMovementSettings

    init(
        state: PlayerState = PlayerState(),
        settings: PlayerMovementSettings = PlayerMovementSettings()
    ) {
        self.state = state
        self.settings = settings
    }

    // MARK: Camera Rotation

    func rotate(
        yawDelta: Float,
        pitchDelta: Float
    ) {

        state.yaw += yawDelta

        state.pitch = max(
            settings.minimumPitch,
            min(
                settings.maximumPitch,
                state.pitch + pitchDelta
            )
        )
    }

    // MARK: Flying Mode

    func setFlying(_ enabled: Bool) {

        state.isFlying = enabled
        state.velocity = .zero
    }

    func toggleFlying() {

        setFlying(!state.isFlying)
    }

    // MARK: Jump

    func jump() {

        guard !state.isFlying,
              state.isGrounded else {
            return
        }

        state.velocity.y = settings.jumpStrength
        state.isGrounded = false
    }

    // MARK: Movement Update

    func update(
        deltaTime: Float,
        moveX: Float,
        moveY: Float,
        verticalInput: Float = 0
    ) {

        guard deltaTime > 0 else {
            return
        }

        let dt = min(deltaTime, 0.05)

        let horizontalInput = SIMD3<Float>(
            moveX,
            0,
            moveY
        )

        var movement =
            state.rightDirection * horizontalInput.x
            + state.horizontalForward * horizontalInput.z

        let movementLength = simd_length(movement)

        if movementLength > 1 {
            movement /= movementLength
        }

        if state.isFlying {

            let speed = settings.flyingSpeed

            state.position += movement * speed * dt

            // Vertical movement is reserved for
            // future jump/fly controls.
            state.position.y +=
                verticalInput * speed * dt

            state.velocity = .zero
            state.isGrounded = false

        } else {

            let speed = settings.walkingSpeed

            state.position.x += movement.x * speed * dt
            state.position.z += movement.z * speed * dt

            state.velocity.y -= settings.gravity * dt

            state.position.y += state.velocity.y * dt

            if state.position.y <= settings.minimumHeight {

                state.position.y = settings.minimumHeight
                state.velocity.y = 0
                state.isGrounded = true

            } else {

                state.isGrounded = false
            }
        }
    }

    // MARK: Teleport

    func teleport(
        to position: SIMD3<Float>
    ) {

        state.position = position
        state.velocity = .zero
        state.isGrounded = false
    }

    // MARK: Reset

    func reset() {

        state = PlayerState()
    }
}
