#!/bin/sh
# Installs with the shell installer and organizes the sample archive
set -e
. /etc/os-release
apt_get() { apt-get -o Acquire::Check-Valid-Until=false update && apt-get install -y curl ca-certificates xz-utils; }
if command -v apt-get >/dev/null; then
  apt_get >/tmp/pkg 2>&1 || {
    sed -i 's|deb.debian.org|archive.debian.org|; s|security.debian.org|archive.debian.org|; /-updates/d' /etc/apt/sources.list
    apt_get >/tmp/pkg 2>&1
  }
else
  dnf install -y curl xz tar >/tmp/pkg 2>&1
fi
export GOOGLE_PHOTOS_TAKEOUT_ORGANIZER_DOWNLOAD_URL=http://127.0.0.1:8000
curl -LsSf $GOOGLE_PHOTOS_TAKEOUT_ORGANIZER_DOWNLOAD_URL/google-photos-takeout-organizer-installer.sh | sh >/tmp/install 2>&1 || { cat /tmp/install; exit 1; }
. "$HOME/.cargo/env"
google-photos-takeout-organizer -i /rehearsal/takeout-001.zip -o /tmp/out >/tmp/run 2>&1 || { cat /tmp/run; exit 1; }
test -s /tmp/out/2024/January/15/photo.jpg
echo "$PRETTY_NAME $(uname -m), glibc $(ldd --version 2>&1 | head -1 | awk '{print $NF}'): $(google-photos-takeout-organizer --version), $(find /tmp/out -type f | wc -l) files"
