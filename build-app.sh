#!/bin/bash
# 编译并打包为 .app（本机自用，ad-hoc 签名）
# 说明：本机 CLT 的 SwiftPM ManifestAPI 库损坏，故直接用 swiftc 编译，不依赖 SwiftPM
# 双架构构建：同时产出 arm64（Apple Silicon）与 x86_64（Intel）两个安装包
set -euo pipefail
cd "$(dirname "$0")"

VERSION="0.1.1"
OUT=".build/release"
DIST="dist"
APP="GLMQuotaBar.app"

mkdir -p "$OUT"

# 双架构编译
for ARCH in arm64 x86_64; do
    swiftc -O \
        -target "${ARCH}-apple-macos13.0" \
        -framework SwiftUI -framework AppKit -framework Security \
        -o "$OUT/GLMQuotaBar-$ARCH" \
        Sources/GLMQuotaBar/*.swift
done

# 组装 .app 并打包
make_app() {
    local arch="$1" app_dir="$2"
    rm -rf "$app_dir"
    mkdir -p "$app_dir/Contents/MacOS"
    cp "$OUT/GLMQuotaBar-$arch" "$app_dir/Contents/MacOS/GLMQuotaBar"
    cat > "$app_dir/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>GLMQuotaBar</string>
    <key>CFBundleIdentifier</key>
    <string>com.zq.GLMQuotaBar</string>
    <key>CFBundleName</key>
    <string>GLMQuotaBar</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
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
    codesign --force --sign - "$app_dir"
}

# 本机自用：项目根目录放当前架构的 .app
NATIVE_ARCH="$(uname -m)"
make_app "$NATIVE_ARCH" "$APP"

# 发布用：双架构 zip
rm -rf "$DIST"
for ARCH in arm64 x86_64; do
    make_app "$ARCH" "$DIST/$ARCH/$APP"
    ditto -c -k --keepParent "$DIST/$ARCH/$APP" "$DIST/GLMQuotaBar-$VERSION-$ARCH.zip"
done

echo "已生成 ${APP}（${NATIVE_ARCH}）"
echo "发布包："
ls -1 "$DIST"/*.zip
