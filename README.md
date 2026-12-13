# 共同制作テンプレート（collab-template）

複数人でゲームを作るための、リポジトリの土台。
エンジン非依存の核と、エンジンごとのパック（Godot / Ren'Py）でできている。
プロジェクト作成直後は全パック入りで、最初にエンジンとアドオンを選んで展開する。
作業は人間だけでも、AI エージェントと一緒でも進められる。

## 使い方

### テンプレ側（1回だけ）

1. この一式を GitHub のリポジトリに置く。
2. そのリポジトリの Settings → General →「Template repository」にチェックを入れる。

### プロジェクト側（作品ごとに）

1. テンプレリポの「Use this template」→「Create a new repository」で新しいリポを作る
   （ファイルだけがコピーされ、履歴は引き継がれない）。
2. リポの Settings を設定する:
   - Pages → Build and deployment → Source を
     「Deploy from a branch: gh-pages / root」にする
   - Actions → General → Workflow permissions で、GitHub Actions が
     PR を作成できるように許可する（テンプレ追随で使う）
   - main の保護（Ruleset）: PR 必須、直接 push・force push・削除は禁止
3. 作業ブランチを作り、エンジンとアドオンを選んで展開する:

   ```sh
   sh tools/expand_engine.sh godot dialogic   # エンジンとアドオンは選んだもの
   sh tools/setup_addons.sh
   ```

   Windows では `.ps1` のほうを使う。展開後は `docs/project/` の
   プロジェクト固有設定を埋め、プロジェクトが開けることを確認して
   PR を出す。マージしたら通常の制作に入れる。

   AI エージェントに任せる場合は、開始手順を読ませる:

   > 「このリポジトリを参照して、`docs/template/START_HERE.md` を見てから作業できる状態にして」

## 構成

```text
docs/template/     核の文書（汎用ルール。同期で上書きされる）
docs/project/      プロジェクト固有の設定（同期で触らない）
tools/             展開とアドオン取得のスクリプト、ダミー生成
engines/godot/     Godot パック（文書は直下、sync/ と initial/ と addons/）
engines/renpy/     Ren'Py パック
```

- アドオン本体と本番リソースは、最終段階までリポジトリに入れない。
  アドオンは `tools/setup_addons.sh`（Windows は `.ps1`）が
  `docs/project/addons.txt` の分だけ取得する。
- テンプレの修正をプロジェクトへ配るのは、プロジェクト側で
  `.github/workflows/template-sync.yml` を手動実行する（PR が作られる）。
- パックの検証はテンプレ側の `validate-packs.yml` が
  展開＋インポート／lint で行う。

詳細は `docs/template/SYNC.md` と各パックの `NOTES.md` を参照。
