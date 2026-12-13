# RESOURCE_CHECK.md — Ren'Py 固有の実素材確認

共通手順は `docs/template/RESOURCE_CHECK.md`。ここには Ren'Py 固有の
書き出し部分だけを書く。

1. 実素材を所定の場所に入れる
   （`docs/template/engines/renpy/RESOURCES.md` の規約と
   `docs/project/SLOTS.md` のパスに従う）
2. Ren'Py で Web 向けに書き出す
   - プロジェクト指定はリポジトリのルートにする（`game/` を直接指定しない）
   - 書き出し先フォルダは速い場所（ローカルディスク上）に置く
3. 以降は共通手順（HTTP サーバー＋一時 URL）に従う
