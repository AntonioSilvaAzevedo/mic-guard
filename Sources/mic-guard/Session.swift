import Darwin
import Foundation

enum Session {
    static let markerURL = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Caches/mic-guard/login")

    static func isFirstRunSinceLogin() -> Bool {
        guard let login = consoleLoginTime() else { return true }
        let current = String(login)
        let previous = try? String(contentsOf: markerURL, encoding: .utf8)
        guard previous != current else { return false }
        try? FileManager.default.createDirectory(
            at: markerURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? current.write(to: markerURL, atomically: true, encoding: .utf8)
        return true
    }

    private static func consoleLoginTime() -> Int? {
        let user = NSUserName()
        var latest: Int?
        setutxent()
        defer { endutxent() }
        while let entry = getutxent() {
            var record = entry.pointee
            guard record.ut_type == USER_PROCESS else { continue }
            let line = withUnsafeBytes(of: &record.ut_line) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
            let name = withUnsafeBytes(of: &record.ut_user) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
            guard line == "console", name == user else { continue }
            latest = max(latest ?? 0, record.ut_tv.tv_sec)
        }
        return latest
    }
}
