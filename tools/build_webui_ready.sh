#!/bin/bash
# Build the ready-made WebUI for a release: qBittorrent's own WebUI for one qBittorrent
# release with Nightseed applied, one folder per version, each built by webui/nightseed.sh
# exactly as the script builds it on a server, plus a README and the licence texts.
#
# usage (from the repository root):  bash tools/build_webui_ready.sh <qBittorrent version> <dir>
# The result is <dir>/nightseed-webui. The release workflow zips it.
set -euo pipefail

version="$1"
work="$2"
dest="$work/nightseed-webui"
mkdir -p "$work"
printf 'version: %s\n' "$version" > "$work/build_version"

for style in nightseed alternative oled auto alternative-auto; do
    NIGHTSEED_SRC=webui NIGHTSEED_OUT="$dest/$style" NIGHTSEED_STYLE="$style" \
        NIGHTSEED_BUILD_VERSION="$work/build_version" bash webui/nightseed.sh
    # the script leaves things as they are when a download fails, so check it built
    if [ ! -f "$dest/$style/private/css/nightseed.css" ]; then
        echo "the $style build for qBittorrent $version failed" >&2
        exit 1
    fi
    rm -f "$dest/$style/.nightseed"
done
rm -f "$work/build_version"

# qBittorrent's files keep their licence; Nightseed's are MIT, its icons Material Icons
mkdir -p "$dest/licenses"
for f in COPYING COPYING.GPLv2 COPYING.GPLv3; do
    curl -fsSL --retry 3 "https://raw.githubusercontent.com/qbittorrent/qBittorrent/release-$version/$f" \
        -o "$dest/licenses/qBittorrent-$f"
done
cp LICENSE "$dest/licenses/Nightseed-LICENSE"
cp tools/material-icons/LICENSE "$dest/licenses/Material-Icons-LICENSE"

cat > "$dest/README.txt" <<EOF
Nightseed for the qBittorrent WebUI, ready to use
Built for qBittorrent $version - https://github.com/Xtenso/qbittorrent-theme

Each folder here is a complete WebUI with Nightseed applied:

  nightseed          rows coloured by state, green progress bars
  alternative        state icons, progress bars in each state's colour
  oled               Nightseed on true black
  auto               Nightseed, light or dark with the WebUI's Color scheme setting
  alternative-auto   Alternative, light or dark with the WebUI's Color scheme setting

To use one, put this folder anywhere qBittorrent can read it. Then in qBittorrent
(the WebUI, or the desktop app with its WebUI on) open Options > WebUI, tick
"Use alternative WebUI" and enter the full path of the version's folder, for
example /path/to/nightseed-webui/auto. Save and reload the page.

The folders are made for qBittorrent $version. After updating qBittorrent,
download the newest one again from the latest release (it's named for the
qBittorrent version it's built for, like this one's
Nightseed-WebUI-qBittorrent-$version.zip): it's rebuilt for every new
qBittorrent release. https://github.com/Xtenso/qbittorrent-theme/releases/latest
For the linuxserver Docker image, Nightseed-WebUI.zip rebuilds itself instead.

What's inside: qBittorrent's own WebUI (github.com/qbittorrent/qBittorrent, tag
release-$version) with a link to the Nightseed stylesheet added to each page,
its icons replaced with Nightseed's and, in the auto versions, a small
colour-scheme script added. qBittorrent's files are under qBittorrent's licence
(licenses/qBittorrent-COPYING); Nightseed's are MIT (licenses/Nightseed-LICENSE),
and its icons are based on Material Icons (Apache 2.0, licenses/Material-Icons-LICENSE).
EOF

echo "built $dest for qBittorrent $version"
