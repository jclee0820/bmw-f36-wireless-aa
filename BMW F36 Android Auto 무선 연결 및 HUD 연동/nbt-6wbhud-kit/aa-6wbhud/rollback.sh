#!/bin/sh
# Go back to the version that was installed before install.sh (from updating.md rollback + env restore).
AA=/opt/aa
PLUG=/opt/hmi/ID5/data/ro/Plugins/NbtAad
ENV=$AA/nbt-aad.env
[ -f "$AA/nbt-aad.old" ] || { echo "[6wbhud] ERROR: $AA/nbt-aad.old not found, nothing to roll back"; exit 1; }
slay -f nbt-aad 2>/dev/null
slay -f kombi-player 2>/dev/null
sleep 1
rm -rf "$AA/nbt-aad.new" "$AA/kombi-player.new" "$AA/NbtAad.new"
mv "$AA/nbt-aad" "$AA/nbt-aad.new"
mv "$AA/nbt-aad.old" "$AA/nbt-aad"
[ -f "$AA/kombi-player.old" ] && { mv "$AA/kombi-player" "$AA/kombi-player.new"; mv "$AA/kombi-player.old" "$AA/kombi-player"; }
[ -d "$AA/NbtAad.old" ] && { mv "$PLUG" "$AA/NbtAad.new"; mv "$AA/NbtAad.old" "$PLUG"; }
[ -f "$ENV.bak-6wbhud" ] && mv "$ENV.bak-6wbhud" "$ENV"
ls -l "$AA"
cat "$ENV"
echo "[6wbhud] Rolled back. Hold the iDrive power button for 30 seconds to reboot."
