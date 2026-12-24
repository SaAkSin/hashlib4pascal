#!/bin/sh
# Replaces src with that of a release of HashLib4Pascal, and lists its folders in arti.json.
# Usage: scripts/update.sh 4.4
# Then look at the changes with git diff, run tests/run.sh and tests/upstream.sh, and change the
# version in README.md.
set -e
if [ $# -ne 1 ]; then
  echo "Usage: $0 <version of HashLib4Pascal>" >&2
  exit 2
fi
VERSION=$1
cd "$(dirname "$0")/.."
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
trap 'exit 1' HUP INT TERM
git -c advice.detachedHead=false -c core.autocrlf=false clone --quiet --depth 1 \
  --branch "v$VERSION" https://github.com/Xor-el/HashLib4Pascal.git "$WORK/upstream"
FROM=$WORK/upstream/HashLib/src
# Packages has the projects of Delphi and Lazarus.
rm -rf "$FROM/Packages"
rm -rf src
cp -R "$FROM" src
cp "$WORK/upstream/LICENSE" LICENSE
{
  sed '/"units": \[/q' arti.json
  find src -name '*.pas' | sed 's|/[^/]*$||' | LC_ALL=C sort -u | sed 's|.*|    "&",|; $s|,$||'
  sed '1,/"units": \[/d' arti.json | sed -n '/^  \]/,$p'
} > "$WORK/arti.json"
cp "$WORK/arti.json" arti.json
echo "src has HashLib4Pascal $VERSION."
