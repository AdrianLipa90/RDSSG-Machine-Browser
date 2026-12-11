#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
DONOR=$(realpath "$1"); V2=$(realpath "$2")
echo "63dc3eaab17c88c6160ca87bc116e997983d4c88db015193495e8c696a6794a9  $DONOR/src/pnv_native.S" | sha256sum -c -
sha256sum -c SOURCE_SHA256SUMS
sed '/^main:$/a\  cmp edi,4\n  jne .Llegacy_entry\n  jmp browser_dispatch\n.Llegacy_entry:' "$DONOR/src/pnv_native.S" > donor_extended.S
cc -O2 -no-pie -Wl,-z,relro,-z,now -x assembler -o pnv-avx2-browser donor_extended.S browser_native.S -lm
bash test_browser.sh "$V2"
cp pnv-avx2-browser pnv-avx2-hotel
cp pnv-avx2-browser pnv-avx2-extended
bash test_cycle.sh
bash test_hotel_feedback_native.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp -a "$DONOR/." "$T/"
make -C "$T" clean all
cp pnv-avx2-browser "$T/bin/pnv-avx2"
bash "$T/tests/test_native.sh"
bash "$T/tests/test_codec.sh"
