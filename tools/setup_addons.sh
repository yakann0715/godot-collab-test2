#!/bin/sh
# docs/project/addons.txt に載っているアドオンだけを取得する入口。
# clone 後、プロジェクトを開く前に1回実行すること。何度実行してもよい。
set -eu

cd "$(dirname "$0")/.."

LIST="docs/project/addons.txt"
if [ ! -f "$LIST" ]; then
    echo "$LIST がありません。アドオンなしとして続けます。"
    exit 0
fi

# コメント行と空行を除いて読む
grep -v '^[[:space:]]*#' "$LIST" | grep -v '^[[:space:]]*$' | while IFS= read -r name; do
    name="$(printf '%s' "$name" | tr -d '[:space:]')"
    script="tools/addons/${name}.sh"
    if [ ! -f "$script" ]; then
        echo "取得定義が見つかりません: $script" >&2
        exit 1
    fi
    echo "== $name =="
    sh "$script"
done

echo "アドオンの準備が終わりました。"
