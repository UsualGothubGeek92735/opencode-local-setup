#!/bin/bash
# Flash Lubuntu 26.04.1 (LTS) live ISO to a USB stick.
# Streams the ISO from the network straight to the USB (no local disk space needed).
# Run from the ChromeOS developer shell:  bash /home/chronos/user/Downloads/flash-lubuntu-live.sh
set -u

URL="https://cdimage.ubuntu.com/lubuntu/releases/26.04.1/release/lubuntu-26.04.1-desktop-amd64.iso"
ISO_BYTES=3927552000
ISO_SHA256="a8038585420f2270845549c6f493e0ec98e68d4b2c49571cbe500a4b5fab3062"

say(){ printf '%s\n' "$*" >&2; }
die(){ say ""; say "ERROR: $*"; exit 1; }

[ "$(id -u)" -eq 0 ] || die "Not root. In crosh type 'shell' (developer mode), then re-run."

if command -v curl >/dev/null 2>&1; then FETCH=curl
elif command -v wget >/dev/null 2>&1; then FETCH=wget
else die "Need curl or wget in the ChromeOS shell."
fi

# --- find the removable USB drive ---
cands=""
for b in /sys/block/sd*; do
    [ -e "$b" ] || continue
    rem=$(cat "$b/removable" 2>/dev/null || echo 0)
    [ "$rem" = "1" ] || continue
    sz=$(cat "$b/size" 2>/dev/null || echo 0)
    [ "$sz" -gt 0 ] || continue
    cands="$cands /dev/$(basename "$b")"
done
set -- $cands
[ $# -ge 1 ] || die "No removable USB drive found. Plug the stick in and re-run."
[ $# -eq 1 ] || die "More than one removable drive found:$cands - unplug the extras and re-run."
dev="$1"
base=$(basename "$dev")
sectors=$(cat "/sys/block/$base/size")
bytes=$((sectors * 512))
gb=$((bytes / 1000000000))
model=$(cat "/sys/block/$base/device/model" 2>/dev/null || echo "(unknown)")

say "USB device : $dev"
say "Model      : $model"
say "Capacity   : about ${gb} GB (${sectors} sectors)"
[ "$bytes" -ge 4200000000 ] || die "Too small. Need ~4.2 GB minimum; 8 GB or more recommended."

# --- unmount anything already mounted from this device ---
while read -r src mnt rest; do
    case "$src" in
        "$dev"*) umount "$mnt" 2>/dev/null && say "Unmounted $mnt" ;;
    esac
done < /proc/mounts
umount /media/removable/* 2>/dev/null || true

say ""
say "################################################################"
say "#  ALL DATA ON $dev WILL BE ERASED.                              "
say "#  Writing Lubuntu 26.04.1 live image (~3.9 GB, 5-20 minutes).  "
say "#  Press Ctrl+C now to cancel.                                  "
say "################################################################"
sleep 6

say ""
say "Downloading + writing in one pass..."
if [ "$FETCH" = "curl" ]; then
    curl -L --fail --retry 3 -sS "$URL" | dd of="$dev" bs=4M
else
    wget -q -O - "$URL" | dd of="$dev" bs=4M
fi
rc=$?
sync
[ $rc -eq 0 ] || die "Write pipeline failed (rc=$rc). The USB is incomplete - re-run."

# --- verify ---
sectors_iso=$((ISO_BYTES / 512))
if command -v sha256sum >/dev/null 2>&1; then HASHER="sha256sum"
elif command -v busybox >/dev/null 2>&1 && busybox sha256sum </dev/null >/dev/null 2>&1; then HASHER="busybox sha256sum"
else HASHER=""; fi

if [ -n "$HASHER" ]; then
    say "Verifying SHA256 by reading the USB back (a few minutes)..."
    got=$(dd if="$dev" bs=512 count="$sectors_iso" 2>/dev/null | $HASHER | cut -c1-64)
    if [ "$got" = "$ISO_SHA256" ]; then
        say "SHA256 OK - the USB is a perfect copy."
    else
        say "SHA256 MISMATCH"
        say "  expected: $ISO_SHA256"
        say "  got     : $got"
        die "The USB looks corrupt. Try a different stick."
    fi
else
    say "No sha256sum found; checking byte count instead."
    wrote=$(dd if="$dev" bs=512 count="$sectors_iso" 2>/dev/null | wc -c)
    [ "$wrote" -eq "$ISO_BYTES" ] || die "Byte-count check failed ($wrote of $ISO_BYTES)."
    say "Byte-count OK ($wrote bytes)."
fi

sync
say ""
say "================================================================"
say " DONE. Bootable Lubuntu live USB is ready on $dev"
say ""
say " Next: reboot the Chromebook. At power-on, hold ESC for the"
say " MrChromebox UEFI boot menu and choose the USB device."
say " (This is a LIVE system - changes are not saved after reboot.)"
say "================================================================"
