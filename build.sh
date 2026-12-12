#!/bin/sh
# Build a statically linked (musl) GenFw from an edk2 checkout.
#
# Meant to run inside an Alpine Linux container of the target architecture,
# so the compiler is native musl gcc and edk2's HOST_ARCH detection just works.
#
# Usage: build.sh <edk2-dir> <out-dir>
set -eu

EDK2=$(realpath "${1:?usage: build.sh <edk2-dir> <out-dir>}")
OUT=${2:?usage: build.sh <edk2-dir> <out-dir>}
SRC="$EDK2/BaseTools/Source/C"
ARCH=$(uname -m)
JOBS=$(nproc)

if [ -f /etc/alpine-release ] && [ "$(id -u)" = 0 ]; then
	# util-linux-static provides libuuid.a, which the GenFw makefile links.
	apk add --no-cache build-base python3 util-linux-dev util-linux-static file
fi

echo "Building GenFw for $ARCH"

make -C "$SRC/Common" -j"$JOBS"
make -C "$SRC/GenFw" -j"$JOBS" EXTRA_LDFLAGS="-static"

mkdir -p "$OUT"
cp "$SRC/bin/GenFw" "$OUT/GenFw"
strip "$OUT/GenFw"

# Sanity checks: must be a static executable that runs. Alpine's gcc defaults
# to PIE, so the result is static-pie: it has a DYNAMIC segment (for
# self-relocation) but no INTERP, i.e. it needs no dynamic loader or libc.
file "$OUT/GenFw"
if readelf -lW "$OUT/GenFw" | grep -q 'INTERP'; then
	echo "error: $OUT/GenFw is not statically linked" >&2
	exit 1
fi
"$OUT/GenFw" --version
