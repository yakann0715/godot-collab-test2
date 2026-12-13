#!/bin/sh
# Dialogic 2.0 Alpha 20 を固定バージョンで addons/dialogic に入れる取得定義。
# 本体はリポジトリに入れない。バージョンを上げるときは URL と SHA256 と
# docs/template/engines/godot/DIALOGIC.md を一緒に直すこと。
set -eu

VERSION="2.0-alpha-20"
URL="https://github.com/dialogic-godot/dialogic/archive/refs/tags/${VERSION}.zip"
SHA256="299b86cb993f0520076fc32f3cad1d6ff7c1103349c2232169843651cba66ac2"
DEST="addons/dialogic"
MARKER="$DEST/.collab-version"

cd "$(dirname "$0")/../.."

if [ -f "$MARKER" ] && [ "$(cat "$MARKER")" = "$VERSION" ]; then
    echo "Dialogic $VERSION は取得済みです。"
    exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Dialogic $VERSION を取得します..."
curl -L -o "$TMP/dialogic.zip" "$URL"

if command -v sha256sum >/dev/null 2>&1; then
    ACTUAL="$(sha256sum "$TMP/dialogic.zip" | awk '{print $1}')"
else
    ACTUAL="$(shasum -a 256 "$TMP/dialogic.zip" | awk '{print $1}')"
fi
if [ "$ACTUAL" != "$SHA256" ]; then
    echo "チェックサムが一致しません。取得を中止します。" >&2
    exit 1
fi

unzip -q "$TMP/dialogic.zip" -d "$TMP/x"
SRC="$(find "$TMP/x" -type d -path '*/addons/dialogic' | head -n 1)"
if [ -z "$SRC" ]; then
    echo "zip の中に addons/dialogic が見つかりませんでした。" >&2
    exit 1
fi

rm -rf "$DEST"
mkdir -p addons
cp -R "$SRC" "$DEST"
printf '%s' "$VERSION" > "$MARKER"
echo "addons/dialogic に配置しました（$VERSION）。"
