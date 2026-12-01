
import Foundation
import Darwin

// MARK: - Performance Snapshot

struct PerformanceSnapshot {

    let fps: Double
    let frameTimeMilliseconds: Double
    let memoryUsageMB: Double
    let drawCalls: Int
    let triangleCount: Int

    static let empty = PerformanceSnapshot(
        fps: 0,
        frameTimeMilliseconds: 0,
        memoryUsageMB: 0,
        drawCalls: 0,
        triangleCount: 0
    )
}

// MARK: - Performance Monitor

final class PerformanceMonitor {

    static let shared = PerformanceMonitor()

    private let lock = NSLock()

    private var frameCount = 0
    private var accumulatedFrameTime: Double = 0
    private var accumulatedDrawCalls = 0
    private var accumulatedTriangles = 0

    private var lastUpdateTime = ProcessInfo.processInfo.systemUptime

    private var currentFPS: Double = 0
    private var currentFrameTime: Double = 0
    private var currentDrawCalls = 0
    private var currentTriangles = 0

    private init() {}

    // MARK: - Record Frame

    func recordFrame(
        deltaTime: Double,
        drawCalls: Int = 0,
        triangleCount: Int = 0
    ) {

        guard deltaTime > 0 else {
            return
        }

        lock.lock()
        defer { lock.unlock() }

        frameCount += 1

        accumulatedFrameTime += deltaTime
        accumulatedDrawCalls += max(0, drawCalls)
        accumulatedTriangles += max(0, triangleCount)

        let now = ProcessInfo.processInfo.systemUptime
        let elapsed = now - lastUpdateTime

        guard elapsed >= 1.0 else {
            return
        }

        currentFPS = Double(frameCount) / accumulatedFrameTime

        currentFrameTime =
            (accumulatedFrameTime / Double(frameCount)) * 1000.0

        currentDrawCalls =
            accumulatedDrawCalls / frameCount

        currentTriangles =
            accumulatedTriangles / frameCount

        frameCount = 0
        accumulatedFrameTime = 0
        accumulatedDrawCalls = 0
        accumulatedTriangles = 0

        lastUpdateTime = now
    }

    // MARK: - Memory Usage

    private func currentMemoryUsageMB() -> Double {

        var info = task_vm_info_data_t()

        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.size /
            MemoryLayout<integer_t>.size
        )

        let result = withUnsafeMutablePointer(to: &info) {
            pointer in

            pointer.withMemoryRebound(
                to: integer_t.self,
                capacity: Int(count)
            ) {
                task_info(
                    mach_task_self_,
                    task_flavor_t(TASK_VM_INFO),
                    $0,
                    &count
                )
            }
        }

        guard result == KERN_SUCCESS else {
            return 0
        }

        return Double(info.phys_footprint) / 1_048_576.0
    }

    // MARK: - Snapshot

    func snapshot() -> PerformanceSnapshot {

        lock.lock()

        let fps = currentFPS
        let frameTime = currentFrameTime
        let drawCalls = currentDrawCalls
        let triangles = currentTriangles

        lock.unlock()

        return PerformanceSnapshot(
            fps: fps,
            frameTimeMilliseconds: frameTime,
            memoryUsageMB: currentMemoryUsageMB(),
            drawCalls: drawCalls,
            triangleCount: triangles
        )
    }

    // MARK: - Reset

    func reset() {

        lock.lock()
        defer { lock.unlock() }

        frameCount = 0
        accumulatedFrameTime = 0
        accumulatedDrawCalls = 0
        accumulatedTriangles = 0

        currentFPS = 0
        currentFrameTime = 0
        currentDrawCalls = 0
        currentTriangles = 0

        lastUpdateTime = ProcessInfo.processInfo.systemUptime
    }
}
