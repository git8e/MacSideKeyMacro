#!/bin/bash
# 构建 release 版并打包成 MacSideKeyMacro.app
# 用法: ./Scripts/package_app.sh [debug|release]   （默认 release）
set -euo pipefail

CONFIG="${1:-release}"
APP_NAME="MacSideKeyMacro"
EXEC_NAME="sidekey-macro"
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BIN_PATH="$ROOT_DIR/.build/$CONFIG/$EXEC_NAME"
APP_PATH="$ROOT_DIR/dist/$APP_NAME.app"

cd "$ROOT_DIR"

echo "==> swift build -c $CONFIG"
swift build -c "$CONFIG"

if [[ ! -f "$BIN_PATH" ]]; then
    echo "找不到可执行文件: $BIN_PATH" >&2
    exit 1
fi

echo "==> 打包 $APP_PATH"
rm -rf "$APP_PATH"
mkdir -p "$APP_PATH/Contents/MacOS" "$APP_PATH/Contents/Resources"
cp "$BIN_PATH" "$APP_PATH/Contents/MacOS/$EXEC_NAME"
cp "$ROOT_DIR/Resources/Info.plist" "$APP_PATH/Contents/Info.plist"

if [[ -f "$ROOT_DIR/Resources/AppIcon.icns" ]]; then
    cp "$ROOT_DIR/Resources/AppIcon.icns" "$APP_PATH/Contents/Resources/AppIcon.icns"
fi

# Prefer the CI signing identity. Local builds fall back to a Developer ID
# identity when one is available, then to ad-hoc signing.
IDENTITY="${SIGN_IDENTITY:-${STABLE_SIGN_IDENTITY:-}}"
if [[ -z "$IDENTITY" ]]; then
    IDENTITY="$(
        security find-identity -v -p codesigning 2>/dev/null \
            | sed -n 's/.*"\(Developer ID Application:.*\)"/\1/p' \
            | head -1
    )"
fi
if [[ -z "$IDENTITY" ]]; then
    IDENTITY="-"
fi

CODESIGN_ARGS=(--force --deep --sign "$IDENTITY")
if [[ "$IDENTITY" != "-" && -n "${SIGNING_KEYCHAIN:-}" ]]; then
    CODESIGN_ARGS+=(--keychain "$SIGNING_KEYCHAIN")
fi

echo "==> 签名: $IDENTITY"
codesign "${CODESIGN_ARGS[@]}" "$APP_PATH"

echo "==> 校验"
codesign --verify --deep --strict --verbose=2 "$APP_PATH"
echo "OK: $APP_PATH"
