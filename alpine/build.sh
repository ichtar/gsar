#!/usr/bin/env bash
# Build sadf for the sysstat tags given as arguments.
# Usage: OUT=/path/to/bin ./build.sh v12.6.0 v12.6.1 ...
set -euo pipefail

OUT=${OUT:-/out}
mkdir -p "$OUT"

[ -d sysstat ] || git clone https://github.com/sysstat/sysstat.git
cd sysstat

for tag in "$@"; do
  echo "=== building $tag ==="
  git checkout -f "$tag"
  git clean -fdx
  ./configure
  # older releases miss this include on musl
  grep -q '<sys/sysmacros.h>' ioconf.c || \
    sed -i '/#include <sys\/stat.h>/a #include <sys/sysmacros.h>' ioconf.c
  make sadf
  cp sadf "$OUT/sadf-$tag"
done
