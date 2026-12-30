#!/bin/bash
set -euo pipefail
VERSION=$1
SOURCE=/src
CACHE=/cache
OUT=/out
BLOOD=blood-0.0.26-linux-x86_64.tar.gz
BLOOD_SHA=48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6
WGPU=wgpu-linux-x86_64-release.zip
WGPU_SHA=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a

echo "ferramentas"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null
apt-get install -y -qq --no-install-recommends clang-19 lld-19 git ca-certificates unzip patchelf pkg-config libwayland-dev libxkbcommon-dev libxkbcommon-x11-dev libxcb1-dev libxcb-randr0-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev libdbus-1-dev >/tmp/apt.log 2>&1 || { tail /tmp/apt.log; exit 1; }
ln -sf /usr/bin/clang-19 /usr/local/bin/clang
ln -sf /usr/bin/ld.lld-19 /usr/local/bin/ld.lld
echo "$BLOOD_SHA  $CACHE/$BLOOD" | sha256sum -c --quiet
echo "$WGPU_SHA  $CACHE/$WGPU" | sha256sum -c --quiet
mkdir -p /opt/blood /tmp/wgpu /work
tar xzf "$CACHE/$BLOOD" -C /opt/blood
unzip -q "$CACHE/$WGPU" -d /tmp/wgpu
cp -r /tmp/wgpu/include/. /usr/local/include/
cp /tmp/wgpu/lib/*.so /usr/local/lib/
ldconfig
export PATH=/opt/blood:$PATH BLOOD_STD_STORE=/opt/blood/std-store BLOOD_CPU=x86-64-v2 BLOOD_NO_RELR=1

echo "compilar"
cp -r "$SOURCE/pkg" "$SOURCE/spikes" "$SOURCE/src" "$SOURCE/workspace.blood" "$SOURCE/package.lock" /work/
cd /work
blood build app.main -o /tmp/blooder-app
blood build cli.main -o /tmp/blooder

echo "montar"
ROOT=/tmp/root
APP=$ROOT/usr/lib/blooder
install -Dm755 /tmp/blooder-app "$APP/blooder-app"
install -Dm755 /tmp/blooder "$ROOT/usr/bin/blooder"
install -Dm644 /usr/local/lib/libwgpu_native.so "$APP/libwgpu_native.so"
strip --strip-unneeded "$APP/blooder-app" "$ROOT/usr/bin/blooder" "$APP/libwgpu_native.so"
patchelf --set-rpath '$ORIGIN' "$APP/blooder-app"
install -Dm644 "$SOURCE/tools/pacote/blooder.desktop" "$ROOT/usr/share/applications/blooder.desktop"
install -Dm644 "$SOURCE/tools/pacote/blooder.png" "$ROOT/usr/share/icons/hicolor/256x256/apps/blooder.png"
install -Dm644 "$SOURCE/LICENSE" "$ROOT/usr/share/doc/blooder/copyright"
install -Dm644 -t "$ROOT/usr/share/doc/blooder/licencas" "$SOURCE"/pkg/app/licenses/*

mkdir -p /tmp/shlib/debian
touch /tmp/shlib/debian/control
cd /tmp/shlib
apt-get install -y -qq --no-install-recommends dpkg-dev >/dev/null 2>&1
DEPENDS=$(dpkg-shlibdeps -O --ignore-missing-info -l"$APP" -e"$APP/blooder-app" -e"$ROOT/usr/bin/blooder" 2>/dev/null | sed 's/^shlibs:Depends=//')
mkdir -p "$ROOT/DEBIAN"
cat > "$ROOT/DEBIAN/control" <<EOF
Package: blooder
Version: $VERSION
Architecture: amd64
Maintainer: Blooder <https://github.com/lucasmarujo/blooder>
Section: admin
Priority: optional
Installed-Size: $(du -sk "$ROOT/usr" | cut -f1)
Depends: $DEPENDS, libvulkan1
Recommends: mesa-vulkan-drivers
Description: Docker containers, light and native
 Shows and controls Docker containers, images, volumes and networks.
EOF
dpkg-deb --root-owner-group --build "$ROOT" "$OUT/blooder_${VERSION}_amd64.deb" >/dev/null

TAR=blooder-$VERSION-linux-x86_64
mkdir -p "/tmp/$TAR"
cp "$APP/blooder-app" "$APP/libwgpu_native.so" "$ROOT/usr/bin/blooder" "$SOURCE/LICENSE" "$SOURCE/tools/pacote/blooder.png" "/tmp/$TAR/"
cp -r "$SOURCE/pkg/app/licenses" "/tmp/$TAR/licencas"
tar czf "$OUT/$TAR.tar.gz" --owner=0 --group=0 -C /tmp "$TAR"
cd "$OUT"
sha256sum "blooder_${VERSION}_amd64.deb" "$TAR.tar.gz" > SHA256SUMS-linux.txt
cat SHA256SUMS-linux.txt
echo "precisa de: $DEPENDS"
objdump -T "$APP/blooder-app" "$APP/libwgpu_native.so" "$ROOT/usr/bin/blooder" | grep -oE 'GLIBC_[0-9.]+' | sort -Vu | tail -1
ls -la "$OUT"
