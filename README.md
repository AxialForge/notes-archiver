# Notes Archiver

A Mac app that keeps a permanent, encrypted archive of Apple Notes and Voice Memos, with a history of every note.

- **Every change is a version.** A timeline shows them, and any two can be compared, with added and removed words marked.
- **Deleted notes and recordings stay**, marked as deleted.
- **Pictures, scans, drawings, tables and files** are kept with the version they belonged to.
- **Search** looks in every version, and in words Notes found in pictures.
- **Voice memos** play inside the app, from memory. Trimmed or renamed ones keep their earlier versions.
- **Private.** Everything is encrypted. The app makes no network connections and has no analytics.

## What it cannot do
- **History starts with the first check.** Edits made before that cannot be brought back. Edits between two checks are saved as one version.
- **Locked notes** are encrypted by Apple. They are listed as locked, and the app never asks for their password. Text archived before a note was locked stays readable in the archive.
- Files that are only in iCloud cannot be fetched. Every check tries again.

## Building
macOS 14.4 or later, Xcode 16 or later. `swift test` runs the tests, `./build-app.sh` builds the app.
See [docs/Architecture.md](docs/Architecture.md). MIT license, credits in [THIRD-PARTY.md](THIRD-PARTY.md).
