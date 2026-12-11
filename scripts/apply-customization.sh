#!/usr/bin/env bash
# Pemakaian: ./apply-customization.sh <dir-source-noctalia> <dir-customization>
set -euo pipefail

SRC="${1:?Path source noctalia empty}"
CUSTOM="${2:?Path folder customization empty}"

[[ -d "$SRC" ]]    || { echo "Source not found: $SRC" >&2; exit 1; }
[[ -d "$CUSTOM" ]] || { echo "custom file not found: $CUSTOM" >&2; exit 1; }

required=(
    wizard/setup_wizard_panel.cpp
    wizard/setup_wizard_panel.h
    assets/noctalia.svg
    assets/noctalia-wallpaper.png
)
for f in "${required[@]}"; do
    [[ -f "$CUSTOM/$f" ]] || { echo "missing custom file: $CUSTOM/$f" >&2; exit 1; }
done

echo "==> replace setup wizard"
install -Dm644 "$CUSTOM/wizard/setup_wizard_panel.cpp" "$SRC/src/shell/setup_wizard/setup_wizard_panel.cpp"
install -Dm644 "$CUSTOM/wizard/setup_wizard_panel.h"   "$SRC/src/shell/setup_wizard/setup_wizard_panel.h"

echo "==> replace logo dan wallpaper"
install -Dm644 "$CUSTOM/assets/noctalia.svg"           "$SRC/assets/noctalia.svg"
install -Dm644 "$CUSTOM/assets/noctalia-wallpaper.png" "$SRC/assets/noctalia-wallpaper.png"

echo "==> replace Noctalia -> Lumora in assets/translations"
TRANS="$SRC/assets/translations"
if [[ -d "$TRANS" ]]; then
    find "$TRANS" -type f -print0 | xargs -0 sed -i \
        -e 's/Noctalia/Lumora/g' \
        -e 's/NOCTALIA/LUMORA/g'
else
    echo "warning: $TRANS not found" >&2
    exit 1
fi

echo "==> done"