#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="Tessera"
APP_BUNDLE="${ROOT_DIR}/${APP_NAME}.app"
CONTENTS="${APP_BUNDLE}/Contents"
MACOS_DIR="${CONTENTS}/MacOS"
RESOURCES_DIR="${CONTENTS}/Resources"

cd "${ROOT_DIR}"

echo "Building ${APP_NAME} (release)..."
mkdir -p /tmp/tessera-cache /tmp/tessera-tmp
TMPDIR=/tmp/tessera-tmp \
CLANG_MODULE_CACHE_PATH=/tmp/tessera-cache \
SWIFT_MODULECACHE_PATH=/tmp/tessera-cache \
swift build --disable-sandbox --cache-path /tmp/tessera-cache/spm -c release -Xswiftc -module-cache-path -Xswiftc /tmp/tessera-cache

BIN_PATH="$(TMPDIR=/tmp/tessera-tmp CLANG_MODULE_CACHE_PATH=/tmp/tessera-cache SWIFT_MODULECACHE_PATH=/tmp/tessera-cache swift build --disable-sandbox --cache-path /tmp/tessera-cache/spm -c release --show-bin-path)/${APP_NAME}"

echo "Packaging ${APP_BUNDLE}..."
rm -rf "${APP_BUNDLE}"
mkdir -p "${MACOS_DIR}" "${RESOURCES_DIR}"

cp "${BIN_PATH}" "${MACOS_DIR}/${APP_NAME}"
chmod +x "${MACOS_DIR}/${APP_NAME}"

# Generate original Tessera 3D Faceted Isometric Cube AppIcon (.icns)
ICONSET_DIR="${ROOT_DIR}/.build/TesseraIcon.iconset"
rm -rf "${ICONSET_DIR}"
mkdir -p "${ICONSET_DIR}"

TMPDIR=/tmp/tessera-tmp CLANG_MODULE_CACHE_PATH=/tmp/tessera-cache SWIFT_MODULECACHE_PATH=/tmp/tessera-cache swift -module-cache-path /tmp/tessera-cache - "${ICONSET_DIR}" <<'SWIFT'
import AppKit
import CoreGraphics

let iconset = CommandLine.arguments[1]
let sizes: [(Int, String)] = [
    (16, "icon_16x16.png"),
    (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"),
    (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"),
    (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"),
    (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"),
    (1024, "icon_512x512@2x.png")
]

for (px, filename) in sizes {
    let s = CGFloat(px)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { continue }

    // Midnight Slate-Navy macOS Squircle
    let pad = s * 0.08
    let tileRect = CGRect(x: pad, y: pad, width: s - pad * 2, height: s - pad * 2)
    let corner = s * 0.225
    let bgPath = CGPath(roundedRect: tileRect, cornerWidth: corner, cornerHeight: corner, transform: nil)

    ctx.saveGState()
    ctx.addPath(bgPath)
    ctx.clip()

    let bgColors = [
        CGColor(srgbRed: 0.055, green: 0.095, blue: 0.165, alpha: 1),
        CGColor(srgbRed: 0.095, green: 0.145, blue: 0.245, alpha: 1)
    ] as CFArray
    if let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: s, y: s), options: [])
    }

    // Soft teal-indigo ambient glow behind the cube
    let glowColors = [
        CGColor(srgbRed: 0.12, green: 0.78, blue: 0.72, alpha: 0.34),
        CGColor(srgbRed: 0.38, green: 0.40, blue: 0.94, alpha: 0.12),
        CGColor(srgbRed: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
    ] as CFArray
    if let glow = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: [0.0, 0.55, 1.0]) {
        ctx.drawRadialGradient(glow, startCenter: CGPoint(x: s * 0.5, y: s * 0.52), startRadius: 0, endCenter: CGPoint(x: s * 0.5, y: s * 0.52), endRadius: s * 0.42, options: [])
    }
    ctx.restoreGState()

    // Crisp rim border
    ctx.addPath(bgPath)
    ctx.setStrokeColor(CGColor(srgbRed: 0.35, green: 0.52, blue: 0.72, alpha: 0.38))
    ctx.setLineWidth(max(1, s * 0.014))
    ctx.strokePath()

    // 3D Faceted Isometric Cube Geometry (y-up in CoreGraphics)
    let cx = s * 0.5
    let cy = s * 0.50
    let r = s * 0.30
    let dx = r * 0.8660254
    let dy = r * 0.5

    let pTop = CGPoint(x: cx, y: cy + r)
    let pUR  = CGPoint(x: cx + dx, y: cy + dy)
    let pLR  = CGPoint(x: cx + dx, y: cy - dy)
    let pBot = CGPoint(x: cx, y: cy - r)
    let pLL  = CGPoint(x: cx - dx, y: cy - dy)
    let pUL  = CGPoint(x: cx - dx, y: cy + dy)
    let pMid = CGPoint(x: cx, y: cy)

    func fillPoly(_ pts: [CGPoint], _ c1: CGColor, _ c2: CGColor, start: CGPoint, end: CGPoint) {
        let p = CGMutablePath()
        p.addLines(between: pts)
        p.closeSubpath()
        ctx.saveGState()
        ctx.addPath(p)
        ctx.clip()
        if let g = CGGradient(colorsSpace: colorSpace, colors: [c1, c2] as CFArray, locations: [0, 1]) {
            ctx.drawLinearGradient(g, start: start, end: end, options: [])
        }
        ctx.restoreGState()
    }

    // Top face: Luminous Electric Teal
    fillPoly(
        [pTop, pUR, pMid, pUL],
        CGColor(srgbRed: 0.30, green: 0.90, blue: 0.82, alpha: 1),
        CGColor(srgbRed: 0.08, green: 0.72, blue: 0.66, alpha: 1),
        start: pTop, end: pMid
    )

    // Left face: Deep Indigo-Violet
    fillPoly(
        [pUL, pMid, pBot, pLL],
        CGColor(srgbRed: 0.44, green: 0.46, blue: 0.96, alpha: 1),
        CGColor(srgbRed: 0.24, green: 0.21, blue: 0.74, alpha: 1),
        start: pUL, end: pBot
    )

    // Right face: Bright Sky-Ocean Cyan
    fillPoly(
        [pMid, pUR, pLR, pBot],
        CGColor(srgbRed: 0.22, green: 0.74, blue: 0.97, alpha: 1),
        CGColor(srgbRed: 0.02, green: 0.46, blue: 0.76, alpha: 1),
        start: pUR, end: pBot
    )

    // Inner nested isometric tessera facet (precision geometric inlay)
    let ir = r * 0.44
    let idx = ir * 0.8660254
    let idy = ir * 0.5
    let iTop = CGPoint(x: cx, y: cy + ir)
    let iUR  = CGPoint(x: cx + idx, y: cy + idy)
    let iLR  = CGPoint(x: cx + idx, y: cy - idy)
    let iBot = CGPoint(x: cx, y: cy - ir)
    let iLL  = CGPoint(x: cx - idx, y: cy - idy)
    let iUL  = CGPoint(x: cx - idx, y: cy + idy)

    let inlay = CGMutablePath()
    inlay.addLines(between: [iTop, iUR, iLR, iBot, iLL, iUL])
    inlay.closeSubpath()
    ctx.addPath(inlay)
    ctx.setStrokeColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.26))
    ctx.setLineWidth(max(1.0, s * 0.012))
    ctx.strokePath()

    // Crisp white specular Y-ridge
    let ridge = CGMutablePath()
    ridge.move(to: pUL); ridge.addLine(to: pMid); ridge.addLine(to: pUR)
    ridge.move(to: pMid); ridge.addLine(to: pBot)
    ctx.addPath(ridge)
    ctx.setStrokeColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.65))
    ctx.setLineWidth(max(1.0, s * 0.016))
    ctx.setLineCap(.round)
    ctx.strokePath()

    // Subtle outer hex stroke
    let outer = CGMutablePath()
    outer.addLines(between: [pTop, pUR, pLR, pBot, pLL, pUL])
    outer.closeSubpath()
    ctx.addPath(outer)
    ctx.setStrokeColor(CGColor(srgbRed: 0.04, green: 0.08, blue: 0.14, alpha: 0.6))
    ctx.setLineWidth(max(1.0, s * 0.012))
    ctx.strokePath()

    if let cgImg = ctx.makeImage() {
        let rep = NSBitmapImageRep(cgImage: cgImg)
        if let png = rep.representation(using: .png, properties: [:]) {
            try? png.write(to: URL(fileURLWithPath: "\(iconset)/\(filename)"))
        }
    }
}
SWIFT

python3 - <<PY
import struct, pathlib
iconset = pathlib.Path("${ICONSET_DIR}")
entries = [
    (b'icp4', 'icon_16x16.png'), (b'icp5', 'icon_32x32.png'), (b'icp6', 'icon_32x32@2x.png'),
    (b'ic07', 'icon_128x128.png'), (b'ic08', 'icon_256x256.png'), (b'ic09', 'icon_512x512.png'),
    (b'ic10', 'icon_512x512@2x.png'), (b'ic11', 'icon_16x16@2x.png'), (b'ic12', 'icon_32x32@2x.png'),
    (b'ic13', 'icon_128x128@2x.png'), (b'ic14', 'icon_256x256@2x.png'),
]
chunks = bytearray()
for ostype, fname in entries:
    data = (iconset / fname).read_bytes()
    chunks += ostype + struct.pack('>I', len(data) + 8) + data
icns = b'icns' + struct.pack('>I', len(chunks) + 8) + chunks
pathlib.Path("${RESOURCES_DIR}/AppIcon.icns").write_bytes(icns)
PY

cat > "${CONTENTS}/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>Tessera</string>
    <key>CFBundleExecutable</key>
    <string>Tessera</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.tessera.macos</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Tessera</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "${APP_BUNDLE}" >/dev/null 2>&1 || true

echo "Done! Built ${APP_BUNDLE}"
