# Guide

![Home](images/home.jpg)

*The pictures show made-up notes.*

## Setting up
1. **Open Notes and Voice Memos once** on this Mac, and wait until everything from your iPhone shows up. Both need to be on in iCloud for that.
2. **Allow Full Disk Access.** Click **Open System Settings** on the setup screen and turn on Notes Archiver. If it is not in the list, click **+** and pick it from Applications. Then reopen the app.
3. **Choose a folder** on this Mac or an attached drive. Network and cloud folders are for backups only: a live database can break there.
4. **Save the recovery key** in a password manager or on paper. It is the only way to open your archive or a backup if this Mac or its Keychain is lost. The app can show it again under Settings > Security, as long as this Mac works.

## The history of a note
Choose a note, and its **History** appears on the right, newest first. Click a version to see the note as it was. **Changes** compares it with the version before, and the two menus let you pick any other pair.

- **History starts with the first check.** Nothing older can be brought back.
- Each check that finds a change saves one version. Edits between two checks are saved together, so more frequent checks keep more steps. You can change that in Settings.
- Text, looks, checkmarks, tables, pictures and drawings count as a change. A new date, folder or pin alone does not.

## Deleted and locked notes
A note you delete stays in the archive, marked **Recently Deleted** and later **Deleted**. "Deleted" means that it is no longer on this Mac. If a note comes back, the mark goes away. Signing out of an account does not mark its notes.

Locked notes are encrypted by Apple. The app lists them by title, and never asks for their password. **If you lock a note that is already archived, its earlier versions stay readable in the archive.** To keep something out of the archive, lock it before the first check that would see it.

## Voice memos
Click play to listen. If you rename or trim a recording, the row shows how many earlier versions there are. Right-click to open a recording in another app.

## Finding things
The search field looks in every version of every note, and in words Notes found in pictures. **In an earlier version** means that the words are no longer in the note. The menu next to it shows only deleted notes, locked ones, or those with earlier versions.

## Checks
The app checks every 15 minutes, after sleep and at login. You can change this in Settings, or pause it from the menu bar. Closing the window does not stop it. **Quit** does.

- Files over 50 MB wait until the Mac is on power, unless you change that.
- If no check has run for 3 days, you get a reminder.

## Backups
Add a drive, network share or iCloud Drive under **Backup**. Backups run by themselves when the Mac is on power and the place can be reached.

- Everything in a backup is encrypted. Your recovery key opens it.
- It keeps 7 daily, 4 weekly and 12 monthly restore points.
- **Verify** reads the whole backup to prove it can be restored. Do this once for each new place, and now and then after that.
- A backup on the same disk as the archive does not help if that disk fails.

## Restoring, or moving to a new Mac
Click **Restore…** under Backup, or **Restore from a backup instead…** on the setup screen of a new Mac. Pick the backup, a restore point and a folder. On a new Mac, type the recovery key. The app restores into a new folder and never changes an existing archive.

Only one Mac should write to an archive.

## New versions
The app never goes online by itself, so it cannot tell you about a new version. Use **Help > Look for a New Version**, which opens the download page in your browser.

## If something goes wrong
| What you see | What to do |
| --- | --- |
| "Cannot read … Turn on Full Disk Access" | Turn it on in System Settings > Privacy & Security, then reopen the app. If it is already on, turn it off and on again. |
| "laid out in a way this version does not know" | A macOS update may have changed Notes or Voice Memos. Your archive was not touched. Look for a new version, or [report it](https://github.com/AxialForge/notes-archiver/issues). |
| "This version could not be read" | The app does not understand this note. Its original data is kept, so a later version of the app may read it. |
| "This archive's key was not found" | Enter your recovery key. |
| Some files are "not on this Mac" | Open those notes or recordings in Apple's app so they download, then check again. |

**When you report a problem, never attach your archive, a recovery key, or screenshots of real notes.**

## Removing the app
Turn off **Start at login** in Settings, quit from the menu bar, and move the app to the Trash. Your archive folder and backups stay until you delete them. The key is in Keychain Access, as "Notes Archiver key". **Without that key or your recovery key, nothing can open the archive again.**
