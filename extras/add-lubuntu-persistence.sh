#!/bin/bash
# OPTIONAL: make the already-flashed Lubuntu USB persistent (saves changes across reboots).
# Run AFTER flash-lubuntu-live.sh, on the same plugged-in USB, from the ChromeOS shell:
#   bash /home/chronos/user/Downloads/add-lubuntu-persistence.sh
#
# If anything here fails, the USB still boots as a normal live system.
# If the USB stops booting afterwards, just re-run flash-lubuntu-live.sh.
set -u

START=7670936   # first free sector after the Lubuntu 26.04.1 ISO layout
say(){ printf '%s\n' "$*" >&2; }
die(){ say ""; say "ERROR: $*"; exit 1; }

[ "$(id -u)" -eq 0 ] || die "Run as root (crosh -> shell)."

cands=""
for b in /sys/block/sd*; do
    [ -e "$b" ] || continue
    [ "$(cat "$b/removable" 2>/dev/null || echo 0)" = "1" ] || continue
    [ "$(cat "$b/size" 2>/dev/null || echo 0)" -gt 0 ] || continue
    cands="$cands /dev/$(basename "$b")"
done
set -- $cands
[ $# -eq 1 ] || die "Need exactly one removable USB plugged in (found:$cands)."
dev="$1"
base=$(basename "$dev")

magic=$(dd if="$dev" bs=1 skip=32769 count=5 2>/dev/null)
[ "$magic" = "CD001" ] || die "$dev does not contain the Lubuntu ISO. Run flash-lubuntu-live.sh first."

while read -r src mnt rest; do
    case "$src" in "$dev"*) umount "$mnt" 2>/dev/null || true ;; esac
done < /proc/mounts
umount /media/removable/* 2>/dev/null || true

# --- 1) add "persistent" to the boot options (in-place, same byte length) ---
tmp=/tmp/lubuntu_iso_head
dd if="$dev" bs=1M count=8 of="$tmp" 2>/dev/null || die "Could not read boot area."
offs=$(grep -abo 'quiet splash' "$tmp" 2>/dev/null | cut -d: -f1)
rm -f "$tmp"
[ -n "$offs" ] || die "Could not find boot options to patch. Is this the right USB?"
n=0
for o in $offs; do
    printf 'persistent  ' | dd of="$dev" bs=1 seek="$o" conv=notrunc 2>/dev/null || die "Patch failed."
    n=$((n + 1))
done
sync
say "Enabled persistent boot mode ($n menu entries patched)."

# --- 2) create + format a casper-rw partition ---
if ! command -v cgpt >/dev/null 2>&1; then
    say "cgpt not available; skipping persistence partition. USB still boots as live."
    exit 0
fi
MK=""
for t in mkfs.ext4 mke2fs; do
    if command -v "$t" >/dev/null 2>&1; then MK="$t"; break; fi
done
if [ -z "$MK" ]; then
    say "mkfs.ext4 not available; skipping persistence partition. USB still boots as live."
    exit 0
fi

dev_sectors=$(cat "/sys/block/$base/size")
size=$((dev_sectors - 34 - START))
[ "$size" -gt 100000 ] || die "Not enough free space for persistence (USB too small)."

say "Extending partition table to the full USB..."
cgpt repair "$dev" >/dev/null 2>&1 || die "cgpt repair failed."

say "Adding casper-rw partition (sector $START, $((size / 2048)) MiB)..."
cgpt add -i 4 -b "$START" -s "$size" -t data "$dev" >/dev/null 2>&1 || die "cgpt add failed."
sync

say "Formatting persistence area as ext4 (label casper-rw)..."
blocks=$((size * 512 / 4096))
"$MK" -F -t ext4 -b 4096 -L casper-rw -E offset=$((START * 512)) "$dev" "$blocks" >/dev/null 2>&1 \
    || die "Formatting failed. USB still boots as live (without persistence)."
sync

say ""
say "================================================================"
say " Persistence enabled on $dev (${size} sectors, ~$((size * 512 / 1000000)) MB)."
say " Boot the USB normally - files and settings will now be saved."
say "================================================================"
