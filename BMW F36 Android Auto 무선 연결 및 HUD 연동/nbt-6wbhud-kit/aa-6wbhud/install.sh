#!/bin/sh
# nbt-aad v1.9.132-6wbhud one-shot installer (PR #468 test build)
# Run on the head unit AFTER these two lines (from updating.md):
#   mount -o remount rw /net/hu-omap/fs/sda0
#   on -f /net/hu-omap/ /bin/sh
# Then:  sh /mnt/umass*/aa-6wbhud/install.sh        (shadow mode, HUD gets nothing)
#   or:  sh /mnt/umass*/aa-6wbhud/install.sh on     (also NBT_HUDTERM=on)

KIT=${0%/*}
USB=${KIT%/*}
AA=/opt/aa
PLUG=/opt/hmi/ID5/data/ro/Plugins/NbtAad
ENV=$AA/nbt-aad.env
MODE=$1

say() { echo "[6wbhud] $*"; }
die() { echo "[6wbhud] ERROR: $*"; echo "[6wbhud] Nothing was changed after this point. Run rollback.sh if files were already moved."; exit 1; }

say "kit folder: $KIT"
for f in nbt-aad kombi-player Releases/libNbtAad.so Releases/NbtAad.manifest Releases/NbtAad.xml; do
  [ -f "$KIT/$f" ] || die "missing $KIT/$f (run prepare-usb.bat on the PC first)"
done
[ -d "$AA" ] || die "$AA not found: is nbt-aad installed?"
( : > "$AA/.rwtest" ) 2>/dev/null || die "$AA is read-only: run the two mount/on lines first"
rm -f "$AA/.rwtest"

say "stopping nbt-aad and kombi-player (errors here are OK)"
slay -f nbt-aad 2>/dev/null
slay -f kombi-player 2>/dev/null
sleep 1

say "backing up current files to *.old"
rm -rf "$AA/nbt-aad.old" "$AA/kombi-player.old" "$AA/NbtAad.old"
[ -f "$AA/nbt-aad" ] && { mv "$AA/nbt-aad" "$AA/nbt-aad.old" || die "backup nbt-aad"; }
[ -f "$AA/kombi-player" ] && { mv "$AA/kombi-player" "$AA/kombi-player.old" || die "backup kombi-player"; }
[ -d "$PLUG" ] && { mv "$PLUG" "$AA/NbtAad.old" || die "backup plugin"; }
if [ -f "$ENV" ] && [ ! -f "$ENV.bak-6wbhud" ]; then
  cp "$ENV" "$ENV.bak-6wbhud" || die "backup env"
fi

say "copying new files"
cp "$KIT/nbt-aad" "$AA/nbt-aad" || die "copy nbt-aad"
cp "$KIT/kombi-player" "$AA/kombi-player" || die "copy kombi-player"
chmod 755 "$AA/nbt-aad" "$AA/kombi-player"
mkdir -p "$PLUG" || die "mkdir plugin"
cp "$KIT"/Releases/* "$PLUG"/ || die "copy plugin files"

say "updating $ENV"
[ -f "$ENV" ] || : > "$ENV"
grep -v '^NBT_CLUSTER=' "$ENV" | grep -v '^NBT_HUDTERM=' | grep -v '^NBT_LOG_FILE=' > "$ENV.tmp"
echo "NBT_CLUSTER=6wb-hud" >> "$ENV.tmp"
echo "NBT_LOG_FILE=$USB/nbt-aad.log" >> "$ENV.tmp"
[ "$MODE" = "on" ] && echo "NBT_HUDTERM=on" >> "$ENV.tmp"
mv "$ENV.tmp" "$ENV" || die "write env"

echo
ls -l "$AA/nbt-aad" "$AA/kombi-player" "$PLUG"
echo "---- $ENV ----"
cat "$ENV"
echo
say "DONE. Hold the iDrive power button for 30 seconds to reboot."
say "Log will be written to $USB/nbt-aad.log (keep the USB stick plugged in)."
