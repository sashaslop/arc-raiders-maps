#!/bin/bash
# Build the native map apps (own window, no browser) from MapViewer.swift.
#   ./make_apps.sh            build all apps
# Old app bundles are moved to a backup folder (printed at the end), never deleted.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd .. && pwd)"
ICONS="$ROOT/app/icons/maps"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/arcmaps-build.XXXXXX")"
BACKUP="$(mktemp -d "${TMPDIR:-/tmp}/arcmaps-old-apps.XXXXXX")"

echo "Compiling…"
swiftc -O -swift-version 5 -target "$(uname -m)-apple-macos13" -framework Cocoa -framework WebKit MapViewer.swift -o "$WORK/MapViewer"

# id | app name | start page | icon png | destination folder
APPS=(
  "menu|ARC Raiders Maps|index.html|$ROOT/app/icon_app.png|$ROOT"
  "dam|Dam Battlegrounds|open-dam.html|$ICONS/dam.png|$ROOT/Map Apps"
  "spaceport|The Spaceport|open-spaceport.html|$ICONS/spaceport.png|$ROOT/Map Apps"
  "buried-city|Buried City|open-buried-city.html|$ICONS/buried-city.png|$ROOT/Map Apps"
  "blue-gate|Blue Gate|open-blue-gate.html|$ICONS/blue-gate.png|$ROOT/Map Apps"
  "riven-tides|Riven Tides|open-riven-tides.html|$ICONS/riven-tides.png|$ROOT/Map Apps"
  "pendola-pass|Pendola Pass|open-pendola-pass.html|$ICONS/pendola-pass.png|$ROOT/Map Apps"
)

for row in "${APPS[@]}"; do
  IFS='|' read -r id name page icon dest <<<"$row"
  B="$WORK/$name.app"
  mkdir -p "$B/Contents/MacOS" "$B/Contents/Resources"
  cp "$WORK/MapViewer" "$B/Contents/MacOS/MapViewer"

  ics="$WORK/$id.iconset"; mkdir "$ics"
  for s in 16 32 128 256 512; do
    sips -z $s $s "$icon" --out "$ics/icon_${s}x${s}.png" >/dev/null
    sips -z $((s*2)) $((s*2)) "$icon" --out "$ics/icon_${s}x${s}@2x.png" >/dev/null
  done
  iconutil -c icns "$ics" -o "$B/Contents/Resources/AppIcon.icns"

  cat > "$B/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>MapViewer</string>
  <key>CFBundleIdentifier</key><string>local.arcmaps.$id</string>
  <key>CFBundleName</key><string>$name</string>
  <key>CFBundleDisplayName</key><string>$name</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>2.0</string>
  <key>CFBundleVersion</key><string>2</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
  <key>ARCStartPage</key><string>$page</string>
</dict></plist>
PLIST
  codesign --force -s - "$B" >/dev/null 2>&1

  mkdir -p "$dest"
  if [ -e "$dest/$name.app" ]; then mv "$dest/$name.app" "$BACKUP/"; fi
  mv "$B" "$dest/$name.app"
  touch "$dest/$name.app"
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$dest/$name.app"
  echo "  built $name"
done
echo "Done. Previous app versions were moved to: $BACKUP"
