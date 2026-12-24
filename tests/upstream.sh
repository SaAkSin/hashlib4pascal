#!/bin/sh
# Runs the tests of HashLib4Pascal itself with the units of this package. They are downloaded,
# because they are larger than the package.
# Usage: tests/upstream.sh 4.4
set -e
if [ $# -ne 1 ]; then
  echo "Usage: $0 <version of HashLib4Pascal>" >&2
  exit 2
fi
cd "$(dirname "$0")/.."
. scripts/paths.sh
. scripts/fpc.sh
OUT=$(pwd)/build/upstream
rm -rf "$OUT"
mkdir -p "$OUT/units"
git -c advice.detachedHead=false clone --quiet --depth 1 --branch "v$1" \
  https://github.com/Xor-el/HashLib4Pascal.git "$OUT/source"
TESTS=$OUT/source/HashLib.Tests
for folder in $(find "$TESTS/src" -type d); do
  PACKAGE_PATHS="$PACKAGE_PATHS -Fu$folder -Fi$folder"
done
compile -v0e "-FU$OUT/units" "-FE$OUT" "-o$OUT/run" "$TESTS/FreePascal.Tests/HashLibConsole.lpr"
cd "$TESTS/FreePascal.Tests"
"$OUT/run" -a --format=plain > "$OUT/result.txt" || { tail -50 "$OUT/result.txt"; exit 1; }
grep '^Number' "$OUT/result.txt"
grep -q '^Number of errors: *0$' "$OUT/result.txt"
grep -q '^Number of failures: *0$' "$OUT/result.txt"
