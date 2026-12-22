import ArchiveCore
import Foundation

/// Where the app finds things. The command line options exist so the app can be
/// run on made-up data (see `make-fixture`) without touching real notes.
struct LaunchOptions: Sendable {
    let archiveOverride: String?
    let keyFile: String?
    let home: String?
    /// Starts with only the menu bar item, as at login.
    let startsInBackground: Bool

    /// Lets a test on made-up data unlock without a fingerprint. Ignored unless the key is given
    /// in a file: whoever has that file can already open the archive.
    let fakesUnlock: Bool

    static let current = LaunchOptions(arguments: CommandLine.arguments)

    init(arguments: [String]) {
        func value(_ name: String) -> String? {
            guard let i = arguments.firstIndex(of: name), i + 1 < arguments.count else { return nil }
            return arguments[i + 1]
        }
        archiveOverride = value("--archive")
        keyFile = value("--key-file")
        home = value("--home")
        fakesUnlock = value("--key-file") != nil && arguments.contains("--fake-unlock")
        startsInBackground = arguments.contains("--background")
    }

    /// False while the app is tried on made-up data.
    var usesRealData: Bool { home == nil }
    /// Settings made while trying made-up data stay apart from the real ones.
    var defaults: UserDefaults { usesRealData ? .standard : UserDefaults(suiteName: "io.github.axialforge.notes-archiver.demo") ?? .standard }
    var sources: SourcePaths { home.map { SourcePaths(home: $0) } ?? SourcePaths() }

    func keyStore(_ id: String) -> KeyStore {
        if let keyFile { return FileKeyStore(URL(fileURLWithPath: keyFile)) }
        return KeychainKeyStore(archiveID: id)
    }

    private static let folderKey = "archiveFolder"

    /// True once an archive has been made here. If its folder is gone, the drive is probably not attached.
    var hasRememberedFolder: Bool { archiveOverride == nil && UserDefaults.standard.string(forKey: Self.folderKey) != nil }

    var archiveFolder: URL {
        URL(fileURLWithPath: archiveOverride ?? UserDefaults.standard.string(forKey: Self.folderKey) ?? NSHomeDirectory() + "/Notes Archive")
    }

    func remember(folder: URL) {
        if archiveOverride == nil { UserDefaults.standard.set(folder.path, forKey: Self.folderKey) }
    }
}
