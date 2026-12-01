
import Foundation

// MARK: - Log Level

enum DiagnosticLogLevel: String, Codable {
    case debug = "DEBUG"
    case info = "INFO"
    case warning = "WARNING"
    case error = "ERROR"
    case critical = "CRITICAL"
}

// MARK: - Log Entry

struct DiagnosticLogEntry: Codable, Identifiable {

    let id: UUID
    let timestamp: Date
    let level: DiagnosticLogLevel
    let category: String
    let message: String

    init(
        level: DiagnosticLogLevel,
        category: String,
        message: String
    ) {
        self.id = UUID()
        self.timestamp = Date()
        self.level = level
        self.category = category
        self.message = message
    }

    var formattedMessage: String {

        let formatter = ISO8601DateFormatter()

        return """
        [\(formatter.string(from: timestamp))] \
        [\(level.rawValue)] \
        [\(category)] \
        \(message)
        """
    }
}

// MARK: - Diagnostic Logger

final class DiagnosticLogger {

    static let shared = DiagnosticLogger()

    private let queue = DispatchQueue(
        label: "com.medalightrt.diagnosticlogger",
        qos: .utility
    )

    private let fileManager = FileManager.default

    private var logFileURL: URL {
        logsDirectory.appendingPathComponent(
            "MedalightRT.log"
        )
    }

    private var logsDirectory: URL {

        let documents = fileManager.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        return documents.appendingPathComponent(
            "Diagnostics",
            isDirectory: true
        )
    }

    private let maximumLogSize: UInt64 = 2 * 1024 * 1024

    private init() {
        prepareDirectory()
    }

    // MARK: - Directory

    private func prepareDirectory() {

        do {

            try fileManager.createDirectory(
                at: logsDirectory,
                withIntermediateDirectories: true
            )

            if !fileManager.fileExists(
                atPath: logFileURL.path
            ) {

                fileManager.createFile(
                    atPath: logFileURL.path,
                    contents: nil
                )
            }

        } catch {

            print(
                "[DiagnosticLogger] Directory error: \(error)"
            )
        }
    }

    // MARK: - Public Logging

    func debug(
        _ message: String,
        category: String = "General"
    ) {
        log(.debug, message, category: category)
    }

    func info(
        _ message: String,
        category: String = "General"
    ) {
        log(.info, message, category: category)
    }

    func warning(
        _ message: String,
        category: String = "General"
    ) {
        log(.warning, message, category: category)
    }

    func error(
        _ message: String,
        category: String = "General"
    ) {
        log(.error, message, category: category)
    }

    func critical(
        _ message: String,
        category: String = "General"
    ) {
        log(.critical, message, category: category)
    }

    // MARK: - Write Log

    func log(
        _ level: DiagnosticLogLevel,
        _ message: String,
        category: String = "General"
    ) {

        let entry = DiagnosticLogEntry(
            level: level,
            category: category,
            message: message
        )

        queue.async { [weak self] in

            guard let self else {
                return
            }

            self.write(entry)
        }
    }

    private func write(
        _ entry: DiagnosticLogEntry
    ) {

        let line = entry.formattedMessage + "\n"

        guard let data = line.data(
            using: .utf8
        ) else {
            return
        }

        do {

            try rotateLogIfNeeded()

            let handle = try FileHandle(
                forWritingTo: logFileURL
            )

            defer {
                try? handle.close()
            }

            try handle.seekToEnd()
            try handle.write(contentsOf: data)

        } catch {

            print(
                "[DiagnosticLogger] Write error: \(error)"
            )
        }
    }

    // MARK: - Log Rotation

    private func rotateLogIfNeeded() throws {

        guard
            fileManager.fileExists(
                atPath: logFileURL.path
            )
        else {
            return
        }

        let attributes = try fileManager.attributesOfItem(
            atPath: logFileURL.path
        )

        let size = attributes[.size] as? UInt64 ?? 0

        guard size >= maximumLogSize else {
            return
        }

        let previousLogURL = logsDirectory
            .appendingPathComponent("MedalightRT.previous.log")

        if fileManager.fileExists(
            atPath: previousLogURL.path
        ) {

            try fileManager.removeItem(
                at: previousLogURL
            )
        }

        try fileManager.moveItem(
            at: logFileURL,
            to: previousLogURL
        )

        fileManager.createFile(
            atPath: logFileURL.path,
            contents: nil
        )
    }

    // MARK: - Read Logs

    func readLatestLogs(
        maximumCharacters: Int = 20000
    ) -> String {

        queue.sync {

            guard let data = try? Data(
                contentsOf: logFileURL
            ) else {
                return ""
            }

            let text = String(
                data: data,
                encoding: .utf8
            ) ?? ""

            return String(
                text.suffix(
                    max(0, maximumCharacters)
                )
            )
        }
    }

    // MARK: - Clear Logs

    func clearLogs() {

        queue.async { [weak self] in

            guard let self else {
                return
            }

            do {

                try Data().write(
                    to: self.logFileURL,
                    options: .atomic
                )

                let previousLogURL = self.logsDirectory
                    .appendingPathComponent(
                        "MedalightRT.previous.log"
                    )

                if self.fileManager.fileExists(
                    atPath: previousLogURL.path
                ) {

                    try self.fileManager.removeItem(
                        at: previousLogURL
                    )
                }

            } catch {

                print(
                    "[DiagnosticLogger] Clear error: \(error)"
                )
            }
        }
    }

    // MARK: - Export Location

    func logFileLocation() -> URL {
        logFileURL
    }
}
