#!/bin/zsh
# Builds "build/Notes Archiver.app". Set UNIVERSAL=1 to include Intel Macs.
# TEST=1 builds "build/Notes Archiver Test.app" with its own ID, so a test never meets the real app or its settings.
set -e -o pipefail
cd "$(dirname "$0")"
# Its own scratch folder, so it can run next to `swift test`.
FLAGS=(-c release --product NotesArchiverApp --scratch-path .build/app)
[[ -n "$UNIVERSAL" ]] && FLAGS+=(--arch arm64 --arch x86_64)
swift build "${FLAGS[@]}"
BIN=$(swift build "${FLAGS[@]}" --show-bin-path)
NAME="Notes Archiver" ID_SUFFIX=""
[[ -n "$TEST" ]] && NAME="Notes Archiver Test" ID_SUFFIX="-test"
APP="${INTO:-build}/$NAME.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/NotesArchiverApp" "$APP/Contents/MacOS/NotesArchiver"
# The debug symbols name every source file with its full path, which has the builder's user name in it.
strip -S "$APP/Contents/MacOS/NotesArchiver"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
# The licenses of everything inside. The app shows this file from its Help menu.
{
  echo "Notes Archiver\n"; cat LICENSE
  echo "\n\nSQLCipher\n"; cat Sources/CSQLCipher/LICENSE.md
  echo "\n\nCredits\n"; cat THIRD-PARTY.md
  for PART in swift-crypto swift-asn1; do
    for FILE in .build/app/checkouts/$PART/(LICENSE|NOTICE).txt; do echo "\n\n$PART, ${FILE:t:r}\n"; cat "$FILE"; done
  done
} > "$APP/Contents/Resources/Licenses.txt"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundleIdentifier</key><string>io.github.axialforge.notes-archiver$ID_SUFFIX</string>
  <key>CFBundleExecutable</key><string>NotesArchiver</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.1</string>
  <key>CFBundleVersion</key><string>3</string>
  <key>LSUIElement</key><true/>
  <key>NSHumanReadableCopyright</key><string>© 2026 AxialForge</string>
  <key>LSMinimumSystemVersion</key><string>14.4</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
</dict></plist>
PLIST
# Always the same identity: macOS ties Full Disk Access and the Keychain item to it.
ID=$(security find-identity -v -p codesigning | awk -F'"' '/Developer ID Application/{print $2; exit}')
[[ -z "$ID" ]] && echo "No Developer ID found: signing ad hoc. Full Disk Access must be granted again after every build."
# Notarizing needs a timestamp from Apple.
STAMP=(); [[ -n "$UNIVERSAL" ]] && STAMP=(--timestamp)
codesign --force "${STAMP[@]}" --options runtime --entitlements Config/App.entitlements --sign "${ID:--}" "$APP"
echo "Built $APP"
