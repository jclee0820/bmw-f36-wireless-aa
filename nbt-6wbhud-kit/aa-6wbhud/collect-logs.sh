#!/bin/sh
# Copy logs + current env to the USB stick (for the PR #468 report). Run without rebooting first.
KIT=${0%/*}
USB=${KIT%/*}
OUT=$USB/aa-logs
mkdir -p "$OUT"
for f in /dev/shmem/nbt-aad.log /dev/shmem/nbt-aad-app.log /opt/aa/nbt-aad.env; do
  [ -f "$f" ] && cp "$f" "$OUT/" && echo "[6wbhud] saved $f"
done
grep Build /dev/shmem/nbt-aad.log 2>/dev/null | tail -1
echo "[6wbhud] Logs are in $OUT. Remove SSID/password/VIN lines before posting anywhere."
