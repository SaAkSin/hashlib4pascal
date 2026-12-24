#!/bin/sh
# Compiles all units with the options of Arti Studio, and runs the tests.
# Set FPC to the compiler to choose another one.
set -e
cd "$(dirname "$0")/.."
. scripts/paths.sh
. scripts/fpc.sh
OUT=build/tests
rm -rf "$OUT"
mkdir -p "$OUT"
# arti.json has to name every folder with units.
sed -n 's|^    "\(src/[^"]*\)",*$|\1|p' arti.json | LC_ALL=C sort > "$OUT/listed"
find src -name '*.pas' | sed 's|/[^/]*$||' | LC_ALL=C sort -u > "$OUT/found"
diff "$OUT/listed" "$OUT/found"
# A program that uses every unit, so that none is forgotten
{
  echo 'program AllUnits;'
  echo 'uses'
  find src -name '*.pas' | sed 's|.*/||; s|\.pas$||' | LC_ALL=C sort | sed '$!s|$|,|; $s|$|;|'
  echo 'begin'
  echo 'end.'
} > "$OUT/AllUnits.dpr"
compile -v0e "-FU$OUT" "-FE$OUT" "$OUT/AllUnits.dpr"
"$OUT/AllUnits"
compile -v0e -gl "-FU$OUT" "-FE$OUT" tests/HashLibTests.dpr
"$OUT/HashLibTests"
