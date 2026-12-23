# Notes Archiver

<img src="docs/images/icon.png" width="96" align="right" alt="Notes Archiver icon">

Notes Archiver keeps a **permanent, encrypted copy of your Apple Notes, with the history of every note**, and of your Voice Memos. If you change or delete something, the earlier version is still there. Everything stays on your Mac.

**[Download the latest version](https://github.com/AxialForge/notes-archiver/releases/latest/download/NotesArchiver.dmg)** · [Website](https://axialforge.github.io/notes-archiver/) · [Guide](docs/Guide.md) · [Privacy](docs/Privacy.md) · [Releases](https://github.com/AxialForge/notes-archiver/releases)

![A note with its history](docs/images/history.jpg)

> **This is a beta.** It has been used on one person's Mac so far. Keep a backup, and do not delete notes because this app has them.

## What it does
- **Archives by itself** from the menu bar: every 15 minutes, after sleep and at login. Later checks only add. Nothing in the archive is removed by one.
- **Saves a version when a note changes.** A timeline shows them all, and any two can be compared, with added and removed words marked. A new date, folder or pin alone is no version.
- **Keeps deleted notes and recordings**, marked as deleted.
- **Keeps what is in a note:** pictures, scans, drawings, tables, checklists and files, with the version they belonged to.
- **Searches every version**, and the words Notes found in your pictures.
- **Plays voice memos** in the app. A renamed or trimmed recording keeps its earlier versions.
- **Backs up**, encrypted, to a drive, a network share or iCloud Drive, and restores with only your recovery key.
- **Locks** behind Touch ID or your Mac password, while checks keep running.

![Two versions compared](docs/images/changes.jpg)

## What it cannot do
- **Bring back edits made before the first check.** History starts there. Edits between two checks are saved as one version.
- **Read locked notes.** Apple encrypts them. They are listed as locked, and the app never asks for their password. What was archived before a note was locked stays readable in the archive.
- Fetch files that exist only in iCloud. It counts them, and tries again on every check.
- Put notes back into Notes, or export them. You can copy text, and open files and recordings.

## Requirements
- macOS 14.4 or later, on Apple silicon or Intel. So far it has been used on macOS 27 with Apple silicon.
- **Full Disk Access.** macOS protects notes and recordings, and this is the only way to read them.
- Notes and Voice Memos turned on in iCloud, if you want what is on your iPhone.

## Install
1. [Download NotesArchiver.dmg](https://github.com/AxialForge/notes-archiver/releases/latest/download/NotesArchiver.dmg), open it, and drag **Notes Archiver** to **Applications**.
2. Open it from Applications and follow the setup. The [guide](docs/Guide.md) explains each step.
3. **Save the recovery key somewhere other than this Mac.** Nobody can recover it for you.

The app is signed with a Developer ID and checked by Apple's notary service, so it opens normally. That is a check for malware, not an App Store review.

## Why isn't it on the Mac App Store?
App Store apps must run in Apple's sandbox, which keeps them away from the Notes database. Reading that database is the whole point of this app, so it is released here instead, free, with its source code public.

## Privacy
No account, no analytics and no ads. The app makes no network connections of its own. The archive is encrypted on disk. [What it reads and stores](docs/Privacy.md).

## Build it yourself
```bash
swift test          # made-up data only, never your own notes
./build-app.sh      # makes build/Notes Archiver.app
```
Needs Xcode 16 or later. [How it works inside](docs/Architecture.md).

To look around with made-up notes instead of your own:
```bash
swift run make-fixture /tmp/demo demo
"build/Notes Archiver.app/Contents/MacOS/NotesArchiver" --home /tmp/demo --archive /tmp/demo-archive --key-file /tmp/demo.key
```

## License
[MIT](LICENSE) © 2026 AxialForge. Includes [SQLCipher](Sources/CSQLCipher/LICENSE.md) and uses Apple's [Swift Crypto](https://github.com/apple/swift-crypto). What is known about Apple's note format comes largely from [apple_cloud_notes_parser](https://github.com/threeplanetssoftware/apple_cloud_notes_parser). [Credits](THIRD-PARTY.md).

Notes Archiver is not made by, or connected to, Apple. Apple Notes, Voice Memos, iCloud and Touch ID are trademarks of Apple Inc.

**More from AxialForge:** [Message Archiver](https://github.com/AxialForge/message-archiver), [Contacts Archiver](https://github.com/AxialForge/contacts-archiver), [Voicemail Archiver](https://github.com/AxialForge/voicemail-archiver)
