# Privacy

Notes Archiver has no account, no analytics and no ads. The authors never see your data.

**Network:** the app makes no connections of its own. Links in the Help menu and in your notes open in your browser when you click them. If you use iCloud Drive or a network share for backups, macOS does the transfer.

## What it reads
| What | Why |
| --- | --- |
| The Notes database and files in `~/Library/Group Containers/group.com.apple.notes` | To archive notes. Opened read-only. |
| The Voice Memos database and recordings in `~/Library/Group Containers/group.com.apple.VoiceMemos.shared` | To archive recordings. Opened read-only. |
| Whether macOS's own list of permissions can be opened | To tell if Full Disk Access is on. Nothing in it is read. |

**Full Disk Access** lets an app read far more than this. macOS has no smaller permission that covers Notes. The source code is public so anyone can check what is read.

## What it stores
- **The archive**, in the folder you choose. The database is encrypted with SQLCipher (AES-256), each file and recording with AES-256-GCM.
- **The key**, in your login Keychain. The recovery key is the same key in readable form.
- **Settings**, such as the schedule and backup locations, in the app's preferences. They hold no notes.
- **Backups**, where you put them. Encrypted with the same key. File names, sizes, dates, and the number of notes, recordings and files can be seen without it.

**The archive remembers what you delete.** That includes earlier versions of notes you change, delete or lock later.

## What is not encrypted
- **Voice memos** play from memory and are not written to disk.
- **Files and recordings you open in another app** are decrypted to a private temporary folder. It is emptied when the app locks, when you close the window and when you quit.
- **Notes itself.** The app does not change how Apple stores your notes. Turn on FileVault to protect them.

## What the lock does
Touch ID or your Mac password guards the window, and locking clears what was loaded. Checks go on while it is locked. It does not protect against software that runs as you with full access to this Mac.

## iCloud Drive
If you add iCloud Drive as a backup place, the app writes encrypted files into it, and macOS uploads them to Apple. Apple cannot read them without your key.

## Other people
Notes others share with you, and recordings of other people, are archived too. Think of them, and follow the law where you live.
