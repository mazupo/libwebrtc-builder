#!/usr/bin/env bash
# Copies the headers to ship out of a WebRTC checkout, for runners without rsync (Windows).
# Keep the filters in sync with "Organize Output" of the arm64 job.
# Usage: collect_headers.sh <webrtc/src> <third_party_libs.txt> <output dir>
set -euo pipefail

src=$1
libs=$(realpath "$2")
mkdir -p "$3"
out=$(realpath "$3")
cd "$src"

# Ship headers only for WebRTC and the third_party libraries bundled into the library.
prune=(-path ./.git -o -path ./build -o -path ./buildtools -o -path ./tools)
for dir in third_party/*/; do
  lib=${dir%/}
  grep -qx "$lib" "$libs" || prune+=(-o -path "./$lib")
done

find . \( "${prune[@]}" \) -prune -o -type f \
  \( -name '*.h' -o -name '*.hpp' -o -name '*.inc' -o -name '*.def' \) \
  ! -name '*unittest*' ! -name '*_test.h' ! -name '*_test.inc' \
  ! -path '*/test/*' ! -path '*/examples/*' ! -path '*/testing/*' -print0 |
  tar --null --files-from=- -cf - | tar -xf - -C "$out"
