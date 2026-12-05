#!/bin/sh
# Usage: sh scripts/build-image.sh OUTPUT PREKERNEL ESP_DIR ESP_SIZE_MIB EFI_BOOT ARCH
#   OUTPUT        Destination GPT disk-image path.
#   PREKERNEL     EFI executable to install in the ESP's EFI/BOOT directory.
#   ESP_DIR       Extra ESP contents; a missing directory is treated as empty.
#   ESP_SIZE_MIB  ESP size in MiB; the disk image adds 2 MiB for GPT and alignment.
#   EFI_BOOT      EFI fallback filename (e.g. BOOTX64.EFI); overrides any ESP copy.
#   ARCH          Architecture name used in unsupported-EFI diagnostics.
set -eu

output=$1
prekernel=$2
esp_dir=$3
esp_size_mib=$4
efi_boot=$5
arch=$6

test -n "$efi_boot" || { echo "Unsupported EFI architecture: $arch" >&2; exit 1; }
for tool in sgdisk mkfs.fat mcopy; do
    command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done

mkdir -p "$(dirname "$output")"
tmp=$(mktemp -d "$(dirname "$output")/.disk.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

mkdir -p "$tmp/tree"
if test -d "$esp_dir"; then cp -R "$esp_dir/." "$tmp/tree/"; fi
mkdir -p "$tmp/tree/EFI/BOOT"
cp "$prekernel" "$tmp/tree/EFI/BOOT/$efi_boot"
truncate -s "${esp_size_mib}M" "$tmp/esp.img"
mkfs.fat -F 32 -S 512 -h 2048 -n ESP "$tmp/esp.img"
for entry in "$tmp/tree"/* "$tmp/tree"/.[!.]* "$tmp/tree"/..?*; do
    if test -e "$entry" || test -L "$entry"; then
        mcopy -s -i "$tmp/esp.img" "$entry" ::/
    fi
done
truncate -s "$((esp_size_mib + 2))M" "$tmp/disk.img"
sgdisk --clear --new=1:2048:+"${esp_size_mib}M" \
    --typecode=1:ef00 --change-name=1:ESP "$tmp/disk.img"
dd if="$tmp/esp.img" of="$tmp/disk.img" bs=1M seek=1 conv=notrunc status=none
mv "$tmp/disk.img" "$output"
echo "Created $output"
