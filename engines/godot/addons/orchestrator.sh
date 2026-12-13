#!/bin/sh
# Orchestrator v2.5.stable を固定バージョンで addons/orchestrator に入れる取得定義。
# 本体はリポジトリに入れない。Godot 4.7.2 対応系統に固定。
# バージョンを上げるときは URL と SHA256 と
# docs/template/engines/godot/ORCHESTRATOR.md を一緒に直すこと。
set -eu

VERSION="v2.5.stable"
URL="https://github.com/CraterCrash/godot-orchestrator/releases/download/${VERSION}/godot-orchestrator-v2.5-stable-plugin.zip"
SHA256="3e4bab7811b89002627495973e1aa0fdf502bb8cec718a2693cce354d203efd7"
DEST="addons/orchestrator"
MARKER="$DEST/.collab-version"

cd "$(dirname "$0")/../.."

if [ -f "$MARKER" ] && [ "$(cat "$MARKER")" = "$VERSION" ]; then
    echo "Orchestrator $VERSION は取得済みです。"
    exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Orchestrator $VERSION を取得します..."
curl -L -o "$TMP/orchestrator.zip" "$URL"

if command -v sha256sum >/dev/null 2>&1; then
    ACTUAL="$(sha256sum "$TMP/orchestrator.zip" | awk '{print $1}')"
else
    ACTUAL="$(shasum -a 256 "$TMP/orchestrator.zip" | awk '{print $1}')"
fi
if [ "$ACTUAL" != "$SHA256" ]; then
    echo "チェックサムが一致しません。取得を中止します。" >&2
    exit 1
fi

unzip -q "$TMP/orchestrator.zip" -d "$TMP/x"
SRC="$(find "$TMP/x" -type d -path '*/addons/orchestrator' | head -n 1)"
if [ -z "$SRC" ]; then
    echo "zip の中に addons/orchestrator が見つかりませんでした。" >&2
    exit 1
fi

rm -rf "$DEST"
mkdir -p addons
cp -R "$SRC" "$DEST"
printf '%s' "$VERSION" > "$MARKER"
echo "addons/orchestrator に配置しました（$VERSION）。"
echo "グラフを編集する場合は、Godot のプロジェクト設定 > プラグインで Orchestrator を有効化してください（開く・実行するだけなら不要）。"
