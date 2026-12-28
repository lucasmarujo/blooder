#!/bin/sh
set -e
BUNDLE=$1
SUM=$2
VERSION=$3
echo "$SUM  $BUNDLE" | sha256sum -c - >/dev/null
apk add --no-cache --quiet iptables ca-certificates
rm -rf /tmp/blooder && mkdir -p /tmp/blooder
tar xzf "$BUNDLE" -C /tmp/blooder
for name in containerd containerd-shim-runc-v2 ctr docker-init docker-proxy dockerd runc; do
  install -m 755 "/tmp/blooder/docker/$name" "/usr/local/bin/$name"
done
rm -rf /tmp/blooder
install -m 755 blooder-agent /usr/local/bin/blooder-agent
tr -d '\r' <boot.sh >/usr/local/bin/blooder-boot
chmod 755 /usr/local/bin/blooder-boot
cat >/etc/wsl.conf <<'CONF'
[automount]
enabled=true
options=metadata
[interop]
enabled=false
appendWindowsPath=false
[network]
hostname=blooder
CONF
echo "$VERSION" >/etc/blooder-version
