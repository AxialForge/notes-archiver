import ArchiveCore
import Foundation

// A small command line tool over the engine, mostly for tests.
let arguments = Array(CommandLine.arguments.dropFirst())
func value(_ name: String) -> String? { arguments.firstIndex(of: name).flatMap { $0 + 1 < arguments.count ? arguments[$0 + 1] : nil } }
func fail(_ text: String) -> Never { FileHandle.standardError.write(Data((text + "\n").utf8)); exit(1) }

guard let command = arguments.first, ["run", "status", "verify"].contains(command), let folder = value("--archive"), let home = value("--home"), let key = value("--key-file") else {
    fail("Usage: notes-archiver run|status|verify --archive <folder> --home <made-up home> --key-file <file>")
}
let place = URL(fileURLWithPath: folder), keys: (String) -> KeyStore = { _ in FileKeyStore(URL(fileURLWithPath: key)) }
do {
    let archive = Archive.exists(at: place) ? try Archive.open(at: place, keyStore: keys) : try Archive.create(at: place, keyStore: keys).archive
    switch command {
    case "run":
        let importer = Importer(archive: archive, paths: SourcePaths(home: home))
        // As if the check ran some days ago, for demos.
        if let days = value("--days-ago").flatMap(Double.init) { importer.now = { Int64((Date().timeIntervalSince1970 - days * 86_400) * 1000) } }
        print(try importer.run())
    case "status": print(try archive.status())
    default:
        let problems = try archive.verify()
        print(problems.isEmpty ? "ok" : problems.joined(separator: "\n"))
        if !problems.isEmpty { exit(2) }
    }
} catch { fail("\(error)") }
