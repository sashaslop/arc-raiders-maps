#!/bin/bash
# Build "ARC Raiders Maps (Windows).zip" in ~/Documents from the shared app folder + the Windows kit.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd .. && pwd)"
OUT="${1:-$HOME/Documents/ARC Raiders Maps (Windows).zip}"
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/arcmaps-win.XXXXXX")"
D="$STAGE/ARC Raiders Maps"
mkdir -p "$D"

rsync -a --exclude '.DS_Store' --exclude '__pycache__' "$ROOT/app" "$D/"
rsync -a --exclude '.DS_Store' kit/ "$D/"
mkdir -p "$D/app/windows"
rsync -a --exclude '.DS_Store' app-windows/ "$D/app/windows/"

# Windows line endings for scripts and the README; README gets a UTF-8 BOM for Notepad
python3 - "$D" <<'EOF'
import os, sys
root = sys.argv[1]
for dp, _, files in os.walk(root):
    for f in files:
        if f.lower().endswith(('.bat', '.ps1', '.txt')):
            p = os.path.join(dp, f)
            data = open(p, 'rb').read().replace(b'\r\n', b'\n').replace(b'\n', b'\r\n')
            if f == 'README.txt' and not data.startswith(b'\xef\xbb\xbf'):
                data = b'\xef\xbb\xbf' + data
            open(p, 'wb').write(data)
EOF

if [ -e "$OUT" ]; then echo "Already exists: $OUT  (move or rename it first)"; exit 1; fi
( cd "$STAGE" && zip -qr -X "$OUT" "ARC Raiders Maps" )
echo "Created: $OUT ($(du -h "$OUT" | cut -f1))"
echo "Staged copy: $STAGE"
