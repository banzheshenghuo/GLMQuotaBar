#!/bin/bash
# 编译并打包为 .app（本机自用，ad-hoc 签名）
# 说明：本机 CLT 的 SwiftPM ManifestAPI 库损坏，故直接用 swiftc 编译，不依赖 SwiftPM
set -euo pipefail
cd "$(dirname "$0")"

OUT=".build/release"
mkdir -p "$OUT"

swiftc -O \
    -target "$(uname -m)-apple-macos13.0" \
    -framework SwiftUI -framework AppKit -framework Security \
    -o "$OUT/zFloatingBall" \
    Sources/zFloatingBall/*.swift

APP="zFloatingBall.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"

cp "$OUT/zFloatingBall" "$APP/Contents/MacOS/zFloatingBall"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>zFloatingBall</string>
    <key>CFBundleIdentifier</key>
    <string>com.zq.zFloatingBall</string>
    <key>CFBundleName</key>
    <string>zFloatingBall</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsArbitraryLoads</key>
        <true/>
    </dict>
</dict>
</plist>
EOF

codesign --force --sign - "$APP"
echo "已生成 $APP"
