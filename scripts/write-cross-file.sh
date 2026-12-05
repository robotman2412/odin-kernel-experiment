#!/bin/sh
# Usage: sh scripts/write-cross-file.sh OUTPUT ARCH CC [CC_ARGS...]
#   OUTPUT      Destination Meson cross-file path.
#   ARCH        Meson host CPU family and CPU (e.g. x86_64 or riscv64).
#   CC          C compiler executable (e.g. clang).
#   CC_ARGS...  Compiler arguments, each passed as a separate argument.
set -eu

output=$1
arch=$2
shift 2

if test "$#" -eq 0; then
    echo "Unsupported architecture: $arch" >&2
    exit 1
fi

mkdir -p "$(dirname "$output")"
{
    printf '%s\n' '[binaries]'
    printf 'c = ['
    printf "'%s'," "$@"
    printf ']\n'
    printf '%s\n' \
        "c_ld = 'lld'" \
        "ar = 'llvm-ar'" \
        "strip = 'llvm-strip'" \
        '[host_machine]' \
        "system = 'none'" \
        "cpu_family = '$arch'" \
        "cpu = '$arch'" \
        "endian = 'little'" \
        '[properties]' \
        'needs_exe_wrapper = true'
} > "$output"
