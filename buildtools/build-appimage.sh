#!/usr/bin/env bash
# 将 Flutter Linux release bundle 打包为 AppImage
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE_DIR="$ROOT/build/linux/x64/release/bundle"
APP_DIR="$ROOT/build/appimage/TouchFish_Client.AppDir"
TOOL="$ROOT/build/appimage/appimagetool-x86_64.AppImage"
OUTPUT="$ROOT/touchfish-linux-x86_64.AppImage"

if [ ! -d "$BUNDLE_DIR" ]; then
  echo "Linux release bundle not found: $BUNDLE_DIR" >&2
  echo "Run 'flutter build linux --release' first." >&2
  exit 1
fi

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR" "$(dirname "$TOOL")"
cp -r "$BUNDLE_DIR/." "$APP_DIR/"

install -m 755 "$ROOT/buildtools/appimage/AppRun" "$APP_DIR/AppRun"
install -m 644 "$ROOT/buildtools/appimage/touchfish-client.desktop" "$APP_DIR/touchfish-client.desktop"
install -m 644 "$ROOT/assets/logo.png" "$APP_DIR/touchfish-client.png"
ln -sf touchfish-client.png "$APP_DIR/.DirIcon"

if [ ! -x "$TOOL" ]; then
  echo "Downloading appimagetool..."
  curl -fsSL --retry 3 -o "$TOOL" \
    "https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage"
  chmod +x "$TOOL"
fi

rm -f "$OUTPUT"
# GitHub Actions 运行容器环境没有 FUSE
# 使用 --appimage-extract-and-run
ARCH=x86_64 "$TOOL" --appimage-extract-and-run "$APP_DIR" "$OUTPUT"
ls -lh "$OUTPUT"
