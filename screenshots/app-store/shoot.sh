#!/bin/bash
# Capture the raw App Store screens from a booted simulator that has a Debug
# build of Flashback installed.
#   screenshots/app-store/shoot.sh <udid> <iphone|ipad> <photo folder> [route...]
set -euo pipefail
cd "$(dirname "$0")/../.."
UDID=$1; DEVICE=$2; PHOTOS=$(cd "$3" && pwd); shift 3
[ $# -gt 0 ] || set -- home storeLobby storeReveal storeZoom storeResults storePodium
mkdir -p "build/shots/$DEVICE"
for route in "$@"; do
  args=(-uiPhotos "$PHOTOS" -flashback.lastNickname Sam)
  [ "$route" = home ] || args+=(-uiRoute "$route")
  daex apple relaunch --device "$UDID" --bundle-id com.yoinklabs.flashback --text -- "${args[@]}" >/dev/null
  sleep 3
  daex apple screenshot --device "$UDID" --no-proof --out "build/shots/$DEVICE/$route.png" --text >/dev/null
  echo "$DEVICE/$route.png"
done
