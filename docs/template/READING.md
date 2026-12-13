# READING.md — 読むもの一覧

このリポジトリで作業する AI が、何を・いつ読むかの一覧。
読む対象の正はこのファイル。文書が増えたら、ここに1行足すだけでよい。
全部を毎回読む必要はない。開始時に読むものと、場面ごとに読むものを分ける。

## 開始時（全員）

- `docs/template/START_HERE.md` — 開始手順そのもの
- `docs/project/PROJECT.md` — プロジェクト固有の設定（エンジンとアドオンの記録を含む）
- `docs/project/ROLES.md` — 役割分担と各役割の進め方

## 役割が決まったら

- 選ばれた役割について `docs/project/ROLES.md` の該当節
- パートナー向け配慮が書かれている場合、対象の側は `docs/project/PARTNER.md`

## 場面ごと（該当するとき）

- 共通ルールの詳細を確認する → `docs/template/RULES.md`
- エンジン固有の注意を確認する →
  `docs/template/engines/<PROJECT.md のエンジン>/NOTES.md`
- アドオンを使う作業をする →
  `docs/template/engines/<エンジン>/` 以下のアドオン文書
  （例: `DIALOGIC.md`。選んだものだけ）
- リソース（画像・動画・音声・3D モデル）の読み込み・差し替えを扱う →
  `docs/template/RESOURCES.md`（共通規約）、
  `docs/template/engines/<エンジン>/RESOURCES.md`（エンジン固有の規約）、
  `docs/project/SLOTS.md`（実際の一覧）
- 実素材での確認をする → `docs/template/RESOURCE_CHECK.md` と
  `docs/template/engines/<エンジン>/RESOURCE_CHECK.md`
- テンプレの修正を他リポへ配る／受け取る → `docs/template/SYNC.md`
