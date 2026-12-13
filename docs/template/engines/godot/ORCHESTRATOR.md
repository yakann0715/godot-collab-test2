# Orchestrator（任意アドオン）

ビジュアルスクリプト用アドオン **Orchestrator**。使うプロジェクトだけが
開始時に選んで取得する。取得定義は `tools/addons/orchestrator.sh` / `.ps1`。
本体はリポジトリに入れない。

- **バージョンは Godot 4.7.2 に対応する v2.5.stable に固定。**
  GDExtension はエンジンとの ABI の組み合わせが厳密で、ずらすと
  動かない・落ちる。Godot を上げるときは Orchestrator の対応系統も
  一緒に確認すること（上げる場合は取得定義のバージョンも揃える）。
- **AI（LLM）は基本使わない。** スクリプトの正は GDScript で、AI が書くのは
  `.gd` のみ。Orchestrator は、人が手元でノードグラフとして流れを
  確認したり微調整したりする場合がある、という位置づけの控え。
- **OScript を含むシーンやリソースのコミットは、取得を済ませた
  環境同士なら問題ない**（開く・実行するだけならプラグインの有効化も不要。
  グラフを編集する場合だけプロジェクト設定で有効化する）。
  取得していない環境ではそのリソースを開けないので、プロジェクトとして
  OScript を使う場合は、全員の環境で取得が済んでいることを前提にし、
  その旨を `docs/project/PROJECT.md` に記録すること。
- Web 書き出しで Orchestrator を使う場合は、`export_presets.cfg` の
  `variant/extensions_support=true` が必要（現行は `false`）。
  `variant/thread_support=false` はそのままにすること（GitHub Pages は
  COOP/COEP ヘッダを付けられないため、no-threads の wasm ビルドで動かす）。
  なお CI の書き出しでも Orchestrator が要る場合は、ワークフロー側でも
  同じ固定バージョンを取得する手順が別途必要になる。
