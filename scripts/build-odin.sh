#!/bin/sh
# Usage: sh scripts/build-odin.sh ARCHIVE TARGET AR [AR_ARGS...]
# Run from the repository root so the prekernel source directory is found.
#   ARCHIVE     Destination static archive; its directory also holds object files.
#   TARGET      Odin target name (e.g. freestanding_amd64_sysv).
#   AR          Archiver executable (e.g. ar or llvm-ar).
#   AR_ARGS...  Extra archiver arguments, placed before rcs and the file paths.
set -eu

archive=$1
target=$2
shift 2
output_dir=$(dirname "$archive")

mkdir -p "$output_dir"
rm -f "$output_dir"/*.o
odin build prekernel "-target:$target" \
    -default-to-nil-allocator -disable-init-fini -no-thread-local \
    "-out:$output_dir/" \
    -build-mode:object -reloc-mode:pic
rm -f "$archive"
"$@" rcs "$archive" "$output_dir"/*.o
