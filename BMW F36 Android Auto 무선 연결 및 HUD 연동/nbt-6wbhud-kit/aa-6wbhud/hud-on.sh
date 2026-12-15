#!/bin/sh
# Step 2 of the test: turn real HUD output on (adds NBT_HUDTERM=on). Reboot afterwards.
ENV=/opt/aa/nbt-aad.env
grep -v '^NBT_HUDTERM=' "$ENV" > "$ENV.tmp" && echo "NBT_HUDTERM=on" >> "$ENV.tmp" && mv "$ENV.tmp" "$ENV" || { echo "[6wbhud] ERROR writing $ENV (run the mount/on lines first)"; exit 1; }
cat "$ENV"
echo "[6wbhud] HUD output ON. Hold the iDrive power button for 30 seconds to reboot."
