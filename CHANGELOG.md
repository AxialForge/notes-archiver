# Changelog

## 0.1.1, beta
Fixes for backups and restores.

- A restore stops if the backup drive disappears halfway. Before, it finished as if all was well, with the remaining files missing
- A damaged file in the archive no longer replaces the good copy in a backup
- A damaged newest restore point no longer looks like a wrong recovery key, so older restore points can be used
- A folder left behind by an interrupted restore no longer blocks the next one

## 0.1.0, beta
First public release.

- Archives Apple Notes and Voice Memos, encrypted, from the menu bar
- A version for every change to a note, with a timeline and a comparison of any two
- Pictures, scans, drawings, tables and files kept with their version
- Deleted notes and recordings kept, and earlier versions of renamed or trimmed recordings
- Search in every version, and in words Notes found in pictures
- Encrypted backups to a drive, network share or iCloud Drive, and restore with the recovery key
- Touch ID lock
