# How it works

```
NoteStore.sqlite + files ---> NotesSource -------\
                                                  Importer ---> Archive (archive.db + media/) ---> app
CloudRecordings.db + files -> VoiceMemosSource --/                   \--> BackupRunner
```

| Part | What it is |
| --- | --- |
| `Sources/ArchiveCore` | The engine: reading, versions, encryption, comparing, backup, restore |
| `Sources/NotesArchiverApp` | The SwiftUI app |
| `Sources/notes-archiver` | A command line tool for tests |
| `Sources/make-fixture` | Makes a made-up home folder: `demo`, `edit 1` to `edit 3`, or a number of notes |

## Promises, each with a test
1. **A crash loses nothing.** Notes, versions and deletion marks land in one transaction. A file is on disk before its row is written.
2. **A version is saved only when a reader could see a change.** Not for a changed date, a move, a pin, or data Apple stored differently.
3. **Nothing archived is deleted or changed.** Database triggers refuse it.
4. **An unknown layout stops that source's check** before its part of the archive is touched. The same goes if most notes can no longer be read.
5. **Apple's original data is kept** for each version. After a better reader is released, older versions are read again (`NoteContent.parser`).
6. **Apple's folders are never written to**, not even SQLite's helper files.

## What decides whether a note changed
`NoteContent.key` covers text, looks, checkmarks, table cells, links, the pages of a scan, and the strokes of a drawing. Pictures and files are compared by their content, because Notes gives a file a new place whenever it writes it. `stamp` is only a shortcut that saves reading a note again.

## Apple's formats are undocumented
- `Tests/ArchiveCoreTests/Apple` holds a note, tables and a scan written by macOS 27's own Notes code from made-up text (`Tools/make-apple-samples.m`).
- `testLayoutOfThisMacOS` builds empty databases from the models macOS ships with, and checks that this app accepts them.

## Rules for contributors
- **Never commit a real database, archive, key, recording or screenshot of real notes.** Use `make-fixture`.
- Never edit a released schema step in `Archive.swift`. Add a new one and raise `schemaVersion`.
- If `NoteContent` reads the same data differently, raise `NoteContent.parser`.
- Never import Apple's `SQLite3` next to `CSQLCipher`. The names collide.

## Releasing
`./release.sh` builds for Apple silicon and Intel, signs, has Apple notarize the disk image, and writes checksums. It stops if a path or user name from this Mac is in the app. It publishes nothing.

## Trying the app on made-up data
`TEST=1 ./build-app.sh` builds a copy with its own ID. Start it with `--home <made-up home> --archive <folder> --key-file <file> --fake-unlock`. `--fake-unlock` works only with `--key-file`: whoever has that file can open the archive anyway.
