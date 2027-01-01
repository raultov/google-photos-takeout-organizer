#!/usr/bin/env bash
# Installs the formula from a local copy of the release, as the README says, and organizes the sample
set -euo pipefail
export HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ENV_HINTS=1 HOMEBREW_NO_INSTALL_CLEANUP=1
if [ "$(uname)" = Linux ]; then eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"; fi
app=google-photos-takeout-organizer
echo "$(brew --version | head -1) on $(uname -sm)"
brew uninstall --ignore-dependencies ffmpeg 2>/dev/null || true
tap="$(brew --repository)/Library/Taps/raultov/homebrew-tap"
mkdir -p "$(dirname "$tap")"
git clone -q https://github.com/raultov/homebrew-tap "$tap"
sed "s|https://github.com/raultov/$app/releases/download/v[0-9.]*|http://127.0.0.1:8000|" "release/$app.rb" > "$tap/Formula/$app.rb"
python3 -m http.server 8000 --bind 127.0.0.1 --directory release >/dev/null 2>&1 &
sleep 3
SECONDS=0
brew install "raultov/tap/$app"
echo "### installed in $SECONDS s"
"$app" --version
if brew list --formula | grep -qx ffmpeg; then echo "the formula should not install FFmpeg"; exit 1; fi
command -v ffmpeg || echo "### no FFmpeg on this machine"
"$app" -i rehearsal/takeout-001.zip -o out
test -s out/2024/January/15/clip.mp4
test -s out/2024/January/15/.thumbnails/photo.jpg.jpg
echo "### photo and video organized"
if [ "$(uname -sm)" != "Darwin x86_64" ]; then
  brew install ffmpeg >/dev/null
  "$app" -i rehearsal/takeout-001.zip -o out
  test -s out/2024/January/15/.thumbnails/clip.mp4.jpg
  echo "### thumbnail of the video, after the FFmpeg command of the README"
fi
if [ "$(uname)" = Linux ]; then
  SECONDS=0
  brew uninstall "$app"
  brew install --build-bottle "raultov/tap/$app"
  brew bottle --no-rebuild --json --root-url https://example.invalid "raultov/tap/$app"
  echo "### bottled in $SECONDS s, as the workflow of the tap does"
fi
