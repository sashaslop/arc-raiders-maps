#!/bin/bash
# Build "ARC Raiders Maps (share).zip" in ~/Documents: Mac apps + map files + README (no personal data).
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd .. && pwd)"
OUT="${1:-$HOME/Documents/ARC Raiders Maps (share).zip}"
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/arcmaps-mac.XXXXXX")"
D="$STAGE/ARC Raiders Maps"; mkdir -p "$D"
rsync -a --exclude '.DS_Store' --exclude '__pycache__' \
  "$ROOT/ARC Raiders Maps.app" "$ROOT/Map Apps" "$ROOT/app" "$D/"
mkdir -p "$D/native"; cp MapViewer.swift make_apps.sh "$D/native/"
cp README-mac.txt "$D/README.txt"
for a in "$D/ARC Raiders Maps.app" "$D/Map Apps/"*.app; do codesign --verify "$a"; done
if [ -e "$OUT" ]; then echo "Already exists: $OUT  (move or rename it first)"; exit 1; fi
ditto -c -k --sequesterRsrc --keepParent "$D" "$OUT"
echo "Created: $OUT ($(du -h "$OUT" | cut -f1))"
