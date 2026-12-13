# RESOURCE_CHECK.md — Godot 固有の実素材確認

共通手順は `docs/template/RESOURCE_CHECK.md`。ここには Godot 固有の
書き出し部分だけを書く。

1. `tools/setup_addons.sh`（Windows は `.ps1`）でアドオンを取得する
2. 実素材を所定の場所に入れる
   - 3D モデルは `docs/template/engines/godot/RESOURCES.md` の規約と
     `docs/project/SLOTS.md` のパスに従う
   - 画像などは `assets/` の所定フォルダへ（`assets_manifest.txt` を参照）
   - 音声は、報告された入手先から用意し、スロット名へのリネームと形式・音量の
     調整をしてから `assets/audio/bgm/` または `assets/audio/se/` へ
3. Godot で Web 向けに書き出す
   - 初回だけエクスポートテンプレートのインストールが必要
   - 書き出し先フォルダは速い場所（ローカルディスク上）に置く
4. 以降は共通手順（HTTP サーバー＋一時 URL）に従う
