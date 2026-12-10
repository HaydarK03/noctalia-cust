#!/usr/bin/env bash
# Pemakaian: ./apply-customization.sh <dir-source-noctalia> <dir-file-kustomisasi>
set -euo pipefail

SRC="${1:?Path source noctalia belum diisi}"
CUSTOM="${2:?Path file kustomisasi belum diisi}"

[[ -d "$SRC" ]]    || { echo "Source tidak ditemukan: $SRC" >&2; exit 1; }
[[ -d "$CUSTOM" ]] || { echo "Folder kustomisasi tidak ditemukan: $CUSTOM" >&2; exit 1; }

echo "==> Menimpa setup wizard"
install -Dm644 "$CUSTOM/setup_wizard_panel.cpp" "$SRC/src/shell/setup_wizard/setup_wizard_panel.cpp"
install -Dm644 "$CUSTOM/setup_wizard_panel.h"   "$SRC/src/shell/setup_wizard/setup_wizard_panel.h"

echo "==> Menimpa logo dan wallpaper"
install -Dm644 "$CUSTOM/noctalia.svg"           "$SRC/assets/noctalia.svg"
install -Dm644 "$CUSTOM/noctalia-wallpaper.png" "$SRC/assets/noctalia-wallpaper.png"

echo "==> Mengganti Noctalia -> Lumora di assets/translations"
TRANS="$SRC/assets/translations"
if [[ -d "$TRANS" ]]; then
    find "$TRANS" -type f -print0 | xargs -0 sed -i \
        -e 's/Noctalia/Lumora/g'
else
    echo "Peringatan: $TRANS tidak ada" >&2
    exit 1
fi

echo "==> Selesai"
