#!/bin/bash
set -euo pipefail
VERSION=$1
mkdir -p "$2"
OUT=$(cd "$2" && pwd)
NSIS=$3
MUSL=$4
shift 4
cd "$(dirname "$0")/../.."
SOURCE=$(pwd)
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/bin/engine" "$OUT"
win() { cygpath -m "$1"; }
blood build app.main -o "$(win "$STAGE")/Blooder.exe"
blood build cli.main -o "$(win "$STAGE")/bin/blooder.exe"
BLOOD_MUSL_SYSROOT="$(win "$MUSL")" blood build agent.main --target x86_64-unknown-linux-musl -o "$(win "$STAGE")/bin/engine/blooder-agent"
cp pkg/engine/boot.sh pkg/engine/setup.sh "$STAGE/bin/engine/"
cp tools/pacote/caminho.ps1 "$STAGE/bin/"
mkdir -p "$STAGE/licencas"
cp pkg/app/licenses/* "$STAGE/licencas/"
printf '\xEF\xBB\xBF' > "$STAGE/LICENSE.txt"
cat LICENSE >> "$STAGE/LICENSE.txt"
rm -f "$STAGE"/*.pdb "$STAGE"/bin/*.pdb
"$NSIS/makensis.exe" -V2 -INPUTCHARSET UTF8 "-DVERSION=$VERSION" "-DSTAGE=$(cygpath -w "$STAGE")" "-DSOURCE=$(cygpath -w "$SOURCE")" "-DOUT=$(cygpath -w "$OUT")" "$@" "$(cygpath -w tools/pacote/windows.nsi)"
cd "$OUT"
sha256sum "Blooder-$VERSION-windows-x64.exe" > SHA256SUMS-windows.txt
cat SHA256SUMS-windows.txt
ls -la
