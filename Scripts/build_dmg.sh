#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="Tessera"
APP_BUNDLE="${ROOT_DIR}/${APP_NAME}.app"
DMG_PATH="${ROOT_DIR}/${APP_NAME}.dmg"
STAGING_DIR="${ROOT_DIR}/.build/dmg-staging"

if [[ ! -d "${APP_BUNDLE}" ]]; then
    "${ROOT_DIR}/Scripts/build_app.sh"
fi

echo "Preparing DMG staging folder..."
rm -rf "${STAGING_DIR}" "${DMG_PATH}"
mkdir -p "${STAGING_DIR}"

cp -R "${APP_BUNDLE}" "${STAGING_DIR}/${APP_NAME}.app"
ln -s /Applications "${STAGING_DIR}/Applications"

echo "Creating compressed ${DMG_PATH}..."
hdiutil create \
    -volname "${APP_NAME}" \
    -srcfolder "${STAGING_DIR}" \
    -ov \
    -format UDZO \
    -imagekey zlib-level=9 \
    "${DMG_PATH}"

rm -rf "${STAGING_DIR}"
echo "Done! Created ${DMG_PATH} ($(du -h "${DMG_PATH}" | awk '{print $1}'))"
