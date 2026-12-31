#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

###############################################################################
# 1. Build the .app (reuse existing build-app.sh)
###############################################################################
bash scripts/build-app.sh

APP="$PWD/dist/OpenNotaro.app"
VOLUME_NAME="OpenNotaro"
DMG_NAME="OpenNotaro.dmg"

# Clean previous DMG
rm -f "$PWD/dist/$DMG_NAME"

###############################################################################
# 2. Create a temporary working directory (cleaned up on exit)
###############################################################################
TMPDIR_WORK="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_WORK"' EXIT

###############################################################################
# 3. Generate a background PNG for the DMG (using Pillow)
###############################################################################

BG_PNG="$TMPDIR_WORK/background.png"
export BG_PNG

python3 <<'PYEOF'
from PIL import Image, ImageDraw, ImageFont
import os

w, h = 750, 450
img = Image.new("RGB", (w, h), "#f5f5f7")
draw = ImageDraw.Draw(img)

# Subtle grid pattern
for x in range(0, w, 30):
    draw.line([(x, 0), (x, h)], fill="#dcdce0", width=1)
for y in range(0, h, 30):
    draw.line([(0, y), (w, y)], fill="#dcdce0", width=1)

# Try to load a nice font; fall back to default
try:
    font_title = ImageFont.truetype("/System/Library/Fonts/Helvetica Neue.ttc", 28)
    font_sub   = ImageFont.truetype("/System/Library/Fonts/Helvetica Neue.ttc", 14)
    font_small = ImageFont.truetype("/System/Library/Fonts/Helvetica Neue.ttc", 10)
except Exception:
    font_title = ImageFont.load_default()
    font_sub   = ImageFont.load_default()
    font_small = ImageFont.load_default()

# Title
draw.text((375, 42), "Installa OpenNotaro", fill="#1d1d1f", font=font_title, anchor="mm")

# Subtitle
draw.text((375, 74), "Trasciona l'icona nella cartella Applicazioni", fill="#86868b", font=font_sub, anchor="mm")

# Applications folder icon
draw.rounded_rectangle([(530, 175), (650, 255)], radius=12, fill="#a8c7fa", outline="#6e9bdb", width=2)
draw.text((590, 215), "Applications", fill="#ffffff", font=font_small, anchor="mm")

# App icon placeholder (circle)
draw.ellipse([(180, 175), (260, 255)], fill="#ff9f0a", outline="#c77c08", width=2)

img.save(os.environ["BG_PNG"], "PNG")
PYEOF

###############################################################################
# 4. Create the DMG using a two-stage approach:
#    Stage A: create a sparsebundle with app + background
#    Stage B: convert to compressed UDZO DMG
###############################################################################

# Create a folder that will become the sparsebundle contents
BUNDLE_CONTENTS="$TMPDIR_WORK/bundle_contents"
mkdir -p "$BUNDLE_CONTENTS/.background"

# Copy the app into the bundle
cp -R "$APP" "$BUNDLE_CONTENTS/$VOLUME_NAME.app"

# Copy the background PNG into .background folder
cp "$BG_PNG" "$BUNDLE_CONTENTS/.background/"

# Stage A: create sparsebundle
SPARSEBUNDLE="$TMPDIR_WORK/$VOLUME_NAME.tmp.sparsebundle"
hdiutil create -volname "$VOLUME_NAME" \
    -srcfolder "$BUNDLE_CONTENTS" \
    -fs HFS+ \
    -format SPARSEBUNDLE \
    "$SPARSEBUNDLE" 2>&1 | grep -v "WARNING" || true

# Stage B: convert to final compressed DMG
hdiutil convert "$SPARSEBUNDLE" \
    -format UDZO \
    -imagekey zlib-level=9 \
    -o "$PWD/dist/$DMG_NAME" 2>&1 | grep -v "WARNING" || true

###############################################################################
# 5. Report results
###############################################################################
FINAL_DMG="$PWD/dist/$DMG_NAME"

echo ""
echo "✅ DMG creato con successo:"
echo "   $FINAL_DMG"
echo ""
echo "Dimensioni: $(du -h "$FINAL_DMG" | cut -f1)"
echo ""
echo "Per installare, apri il DMG e trasciona OpenNotaro.app"
echo "nella cartella Applicazioni."
