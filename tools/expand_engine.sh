#!/bin/sh
# エンジンパックを展開する（最初の1回だけ）。
# 使い方: sh tools/expand_engine.sh <エンジン> [アドオン...]
# 例:     sh tools/expand_engine.sh godot dialogic
#         sh tools/expand_engine.sh renpy
# 人間でも AI でも同じ手順で展開できるようにするためのもの。
set -eu

cd "$(dirname "$0")/.."

if [ $# -lt 1 ]; then
    echo "使い方: sh tools/expand_engine.sh <エンジン> [アドオン...]" >&2
    echo "選べるエンジン:" >&2
    ls engines 2>/dev/null >&2 || echo "  (engines/ がありません。展開済みです)" >&2
    exit 1
fi

ENGINE="$1"
shift
PACK="engines/$ENGINE"

if [ ! -d "$PACK" ]; then
    echo "エンジンが見つかりません: $ENGINE" >&2
    echo "選べるエンジン:" >&2
    ls engines >&2
    exit 1
fi

# アドオンの取得定義があるか先に確かめる
for addon in "$@"; do
    if [ ! -f "$PACK/addons/$addon.sh" ]; then
        echo "アドオンの取得定義が見つかりません: $ENGINE / $addon" >&2
        exit 1
    fi
done

VERSION="$(cat "$PACK/VERSION")"
echo "$ENGINE $VERSION を展開します。"

# 雛形と同期対象を配置そのままにコピーする
cp -R "$PACK/initial/." ./
cp -R "$PACK/sync/." ./

# エンジン固有の文書
mkdir -p "docs/template/engines/$ENGINE"
cp "$PACK"/*.md "docs/template/engines/$ENGINE/"

# アドオンの取得定義
if [ -d "$PACK/addons" ]; then
    mkdir -p tools/addons
    cp -R "$PACK/addons/." tools/addons/
fi

# PROJECT.md にエンジンとバージョンを記録する
if [ -f docs/project/PROJECT.md ]; then
    sed -i.bak \
        -e "s|^- エンジン:.*|- エンジン: $ENGINE|" \
        -e "s|^- エンジンバージョン:.*|- エンジンバージョン: $VERSION|" \
        docs/project/PROJECT.md
    rm -f docs/project/PROJECT.md.bak
fi

# 選んだアドオンを addons.txt に記録する
touch docs/project/addons.txt
for addon in "$@"; do
    if ! grep -qx "$addon" docs/project/addons.txt; then
        printf '%s\n' "$addon" >> docs/project/addons.txt
    fi
done

# Dialogic を選んだ場合は project.godot に必要な設定を足す
for addon in "$@"; do
    if [ "$ENGINE" = "godot" ] && [ "$addon" = "dialogic" ] && [ -f project.godot ]; then
        if ! grep -q 'Dialogic=' project.godot; then
            cat >> project.godot <<'EOF'

[autoload]

Dialogic="*uid://ds2q0uclmolvu"

[dialogic]

directories/dch_directory={}
directories/dtl_directory={}
layout/style_directory={}

[editor_plugins]

enabled=PackedStringArray("res://addons/dialogic/plugin.cfg")

[input]

dialogic_default_action={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":16,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194309,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
, Object(InputEventMouseButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":true,"double_click":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":16,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":32,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":16,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":88,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
, Object(InputEventJoypadButton,"resource_local_to_scene":false,"resource_name":"","device":0,"button_index":0,"pressure":0.0,"pressed":false,"script":null)
]
}
EOF
            echo "project.godot に Dialogic の設定を足しました。"
        fi
    fi
done

# パック一式を片付ける (ワークフローファイルは触らない)
rm -rf engines

echo "展開が終わりました。"
echo "次にやること:"
echo "  1. sh tools/setup_addons.sh でアドオンを取得する"
echo "  2. docs/project/PROJECT.md と ROLES.md を埋める"
echo "  3. プロジェクトが開けることを確認して、ブランチと PR を出す"
