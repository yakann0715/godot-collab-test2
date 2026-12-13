# Godot の注意書き

Godot パックの内容と、固有の注意。対応バージョンは `VERSION`（4.7.2）。

## パックの内容

- `.github/workflows/pages.yml` — Web 書き出し → GitHub Pages 公開（エンジン統合版）。
  main への push はルート `/` へ、作業ブランチへの push は `/<ブランチ名>/` へ公開する。
  公開先は gh-pages ブランチ（Pages の Source を「Deploy from a branch: gh-pages / root」に設定）。
  インポート前に `tools/setup_addons.sh` でアドオンを取得する。
- `.github/workflows/cleanup-preview.yml` — ブランチ削除時に、そのブランチの公開フォルダを消す。
- `initial/` — プロジェクト雛形（`project.godot` 1280×720・Compatibility・日本語フォント指定済み、
  `scenes/main.tscn` ＋ `scripts/main.gd` の最小サンプル、`icon.svg`）。
  解像度やレンダラは既定であり、変える場合は `docs/project/PROJECT.md` に記録する。
- `sync/export_presets.cfg` — Web プリセット。
- `sync/assets/fonts/` — 日本語フォント（M PLUS 1p）。
- `addons/` — アドオンの取得定義（Dialogic、Orchestrator）。
  本体はリポジトリに入れず、選んだプロジェクトだけが取得する。
  詳細は `DIALOGIC.md` と `ORCHESTRATOR.md`。

## 微調整可能な作り方

担当によらず、後から微調整が必要になる可能性がある 3D／2D オブジェクトは、
コードに直書きせず、エディタで調整できる形で作る。微調整を誰が担うかは
プロジェクト側の分担（`docs/project/ROLES.md`）で決まるが、作り方の約束は
担当によらず同じにする。

- 微調整しそうなオブジェクトは、`main.gd` 等のスクリプトに座標・大きさ・
  生成処理を直書きせず、独立した `.tscn` シーンとして作る。
- 配置・回転・大きさはシーンファイルに保存する。スポーン位置は
  `Marker3D` / `Marker2D` ノードで示す（どちらも編集用の位置の目印で、
  エディタでは十字表示される）。
- 見た目と当たり判定は、編集できる子ノード（メッシュ、スプライト、
  CollisionShape 等）で持つ。スクリプト側は動きのロジックだけを持つ。
- 微調整しそうな数値（速度・間隔・検知範囲・表示サイズ・タイミング・
  確率・回数など）は、スクリプトの中に直書きせず、事前に `@export` で
  公開し、インスペクタから変えられるようにする。
  範囲が決まっている値は `@export_range`、選択肢は enum 等のヒントを使う。
- `@export` の値はシーン側に保存され、スクリプト側の初期値を上書きする。
  後からコード側の初期値を変えても、保存済みのインスタンスには効かない
  ことに注意する。
- 最初の納品分では、節目の確認で「シーンが分かれているか」
  「`@export` が出ているか」を見る。形が決まれば、以降は同じ形で増える。

### `.tscn` の作り方（AI / CLI）

- シーン（`.tscn`）とスクリプト（`.gd`）はどちらもテキスト形式。
  AI が直接読み書きできるのが Godot の強み。
- `.tscn` は外部リソース（`ext_resource`）、内部リソース（`sub_resource`）、
  ノード、接続の順に並ぶ。Godot 4 系は `format=3` で、リソースは文字列 UID で
  参照される。4.6 以降で保存したシーンにはノードの `unique_id` も付く。
  既存シーンを直接編集する場合は、UID と `unique_id` を勝手に変えたり
  重複させたりしないこと。
- 単純なシーンはテキストとして直接書いてよい。`sub_resource`
  （当たり判定形状、マテリアル、アニメーション等）やインスタンス化した
  子シーンの上書きが絡む複雑なシーンは、生成用 GDScript を headless で
  実行してノードを組み、`PackedScene` として保存させるほうが確実。
  その際、子ノードは `add_child` の後に owner をルートに設定しないと
  保存されない。
- どちらで作っても、手で大きく書き換えた後は必ず読み込みチェックを通す。
  CLI では `godot --headless --path <project> --import`（インポート完了まで
  待って終了）と、`--check-only --script <script>`（構文チェックのみ）が使える。
  CLI で実行するスクリプトは `SceneTree` か `MainLoop` を継承すること。
- `.godot/` フォルダはインポートのキャッシュで、再生成できるのでコミットしない
  （`.gitignore` 済み）。一方、素材ファイルの横にできる `*.import` ファイルは
  インポート設定そのものなので、素材と一緒にコミットする。
- アドオン本体（`addons/dialogic/`、`addons/orchestrator/`）もコミットしない
  （`.gitignore` 済み）。取得は `tools/setup_addons.sh` で行う。

## バージョンの固定

- Godot のバージョンは **4.7.2** に固定する。バージョンが書いてある場所は2か所:
  ワークフロー（`.github/workflows/pages.yml` の `GODOT_VERSION`）と
  `project.godot` の `config/features`。パックの `VERSION` と揃えること。
- バージョンを上げるときは、この2か所と書き出しテンプレートを揃える。
  プロジェクトを開くエディタの版と書き出しの版がずれると、書き出しが失敗したり
  シーンの形式が勝手に変換されたりする。

## Web 書き出しの前提（重要）

Web 公開を使うプロジェクトでの前提。使わない場合は `docs/project/PROJECT.md` に
その旨を記録し、この節は読み飛ばしてよい。

- スクリプトは **GDScript** で書く。C# プロジェクトは Web に書き出せない。
- レンダラは **Compatibility**（`project.godot` で設定済み）。Web で動くのはこれだけ。
- `export_presets.cfg` の `variant/thread_support=false`（4.3 以降の既定）により、
  COOP/COEP ヘッダを付けられない GitHub Pages でもそのまま動く。
- 書き出し一式の中心は `index.wasm`（圧縮前で約40MB）。Pages のサイト全体上限 1GB が
  実質の制約になるので、素材の容量とブランチ公開の数に注意する。

## Godot 固有の注意

- 日本語フォントはプロジェクトに同梱する。雛形では `assets/fonts/` に置き、
  `project.godot` の `gui/theme/custom_font` で指定済み（`default_font` は効かないので使わないこと。Web版で日本語が四角になる）。
  既定フォントには日本語グリフがなく、そのままだと日本語が表示されない。
- Web 版はブラウザのサンドボックス内なので、実ファイルや OS には触れない。
  メタ演出は作中の仮想環境として再現する形になる。
- Web 版の更新がブラウザで反映されないときは、ブラウザと CDN のキャッシュを
  疑う。確認はシークレットウィンドウが確実。

## ワークフローの注意

- 公開キュー（concurrency）はブランチごとに分かれている
  （`group: pages-publish-${{ github.ref }}`、`cancel-in-progress: false`）。
  別ブランチへの push で真ん中の実行が押し出されてキャンセルされることはない。
  ただし gh-pages は1本の共有ブランチなので、2つのデプロイが
  全く同時に終わると片方が失敗することがある（再実行で直る）。
- Godot 本体と成果物は必ずリポジトリの外（`$RUNNER_TEMP`）に置く。
- ブランチ名は英小文字とハイフンのみ（公開 URL のフォルダ名になるため）。

## ローカルでの確認

- 書き出しと読み込みチェックは Actions が毎回行うので、普段の確認はテスト公開で足りる。
- 手元で書き出したい節目だけ、各自の環境に Godot 4.7.2 エディタを用意して
  Web プリセットで書き出す（書き出しテンプレートのインストールが初回だけ要る）。
