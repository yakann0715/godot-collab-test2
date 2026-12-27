# リソーススロット一覧（プロジェクト固有）

実際のスロット一覧はここに置く。共通規約は `docs/template/RESOURCES.md`、
エンジン固有の規約（置き場所・形式）は
`docs/template/engines/godot/RESOURCES.md` が正。

実素材が無い間は、画像・モデルはシーン内のダミーノード表示、
音声は無音で正常に動く。実素材は下表のパスに同名で置くだけで差し替わる
（コード変更なし）。バイナリのダミーファイルは置かない。

## 分担

- スロットを決める人: パートを作る側（演出シナリオ担当側）
- 素材を作る人: 未定
- 音声を探す人 / 入手・調整する人: 未定（探すのは演出側、入手・調整は管理側を想定。
  報告はスロット名・入手先リンク・タイミングの3点セット）

## 画像

| スロット | パス | 用途 | サイズ | 備考 |
|---|---|---|---|---|
| horror_intro_background | `assets/images/horror_intro_background.png` | ノベル導入の背景 | 1280×720 | 無ければドアのシルエット表示 |
| sniper_background | `assets/images/sniper_background.png` | スナイパー背景 | 1280×720 | 無ければコード描画の廃墟 |
| sniper_gunner | `assets/images/sniper_gunner.png` | スナイパー射手（背面） | 透過PNG、表示サイズはシーンで調整 | 無ければダミー表示 |
| sniper_enemy | `assets/images/sniper_enemy.png` | スナイパー敵ロボット | 透過PNG | 無ければダミー表示 |
| fairy_background | `assets/images/fairy_background.png` | 妖精背景 | 1280×720 | 無ければ層状ダミー背景 |
| fairy_heroine | `assets/images/fairy_heroine.png` | 妖精 | 透過PNG | 無ければダミー表示 |
| fairy_enemy_crow | `assets/images/fairy_enemy_crow.png` | カラス | 透過PNG | 無ければダミー表示 |
| fairy_enemy_bat | `assets/images/fairy_enemy_bat.png` | コウモリ | 透過PNG | 無ければダミー表示 |
| fairy_enemy_cloud | `assets/images/fairy_enemy_cloud.png` | 嵐雲 | 透過PNG | 無ければダミー表示 |
| fairy_enemy_bee | `assets/images/fairy_enemy_bee.png` | ハチ | 透過PNG | 無ければダミー表示 |
| vampire_background | `assets/images/vampire_background.png` | 吸血鬼背景 | 1280×720 | 無ければダミー背景 |
| vampire_heroine | `assets/images/vampire_heroine.png` | 吸血鬼少女 | 透過PNG | 無ければダミー表示 |
| vampire_enemy_hunter | `assets/images/vampire_enemy_hunter.png` | 狩人 | 透過PNG | 無ければダミー表示 |
| vampire_enemy_ghost | `assets/images/vampire_enemy_ghost.png` | 幽霊 | 透過PNG | 無ければダミー表示 |
| vampire_enemy_knight | `assets/images/vampire_enemy_knight.png` | 聖騎士 | 透過PNG | 無ければダミー表示 |
| item_battery | `assets/images/item_battery.png` | 乾電池アイコン（メニュー） | 透過PNG | 無ければ文字のみ |
| item_drink | `assets/images/item_drink.png` | スタミナドリンクアイコン（メニュー） | 透過PNG | 無ければ文字のみ |
| item_memo | `assets/images/item_memo.png` | 日記の破片アイコン（メニュー） | 透過PNG | 無ければ文字のみ |
| item_diary | `assets/images/item_diary.png` | 日記の破れた紙アイコン（メニュー） | 透過PNG | 無ければ文字のみ |

## 動画

（現在スロットなし）

## 音声

読み込みはオートロード `AudioSlots`（`scripts/common/audio_slots.gd`）。
BGM は OGG ループ、SE は WAV（長め・ループは OGG）。実ファイルが無ければ無音。

| スロット | パス | 用途 | タイミング | 備考 |
|---|---|---|---|---|
| bgm_menu | `assets/audio/bgm/bgm_menu.ogg` | メニューBGM | ゲームセレクト表示中ずっと | ループ |
| bgm_horror | `assets/audio/bgm/bgm_horror.ogg` | ホラーBGM | 3D探索開始から終了まで | ループ |
| bgm_sniper | `assets/audio/bgm/bgm_sniper.ogg` | スナイパーBGM | ゲーム開始から終了まで | ループ |
| bgm_fairy | `assets/audio/bgm/bgm_fairy.ogg` | 妖精BGM | ゲーム開始から終了まで | ループ |
| bgm_vampire | `assets/audio/bgm/bgm_vampire.ogg` | 吸血鬼BGM | ゲーム開始から終了まで | ループ |
| ui_confirm | `assets/audio/se/ui_confirm.wav` | UI決定音 | メニューのボタンを押した時に1回 | |
| horror_pickup | `assets/audio/se/horror_pickup.wav` | アイテム取得音 | 床アイテムを拾った時に1回 | |
| horror_item_use | `assets/audio/se/horror_item_use.wav` | アイテム使用音 | メニューでアイテムを使った時に1回 | |
| horror_talk | `assets/audio/se/horror_talk.wav` | 会話音 | 生徒に話しかけた時に1回 | |
| horror_caught | `assets/audio/se/horror_caught.wav` | 捕獲音 | つかまった時に1回 | |
| horror_clear | `assets/audio/se/horror_clear.wav` | 脱出音 | 脱出成功時に1回 | |
| horror_heartbeat | `assets/audio/se/horror_heartbeat.ogg` | 心臓音 | 追跡者活動中、近いほど大きく | ループ、音量は距離で変化。学校編では追跡者未登場のため鳴らない |
| sniper_shot | `assets/audio/se/sniper_shot.wav` | 射撃音 | 撃った時に1回 | |
| sniper_reload | `assets/audio/se/sniper_reload.wav` | 装填音 | リロード開始時に1回 | |
| sniper_hit | `assets/audio/se/sniper_hit.wav` | 命中音 | 敵に当たった時に1回 | |
| sniper_hurt | `assets/audio/se/sniper_hurt.wav` | 被弾音 | 敵弾を受けた時に1回 | |
| sniper_wave_clear | `assets/audio/se/sniper_wave_clear.wav` | ウェーブクリア音 | ウェーブを終えた時に1回 | |
| fairy_item | `assets/audio/se/fairy_item.wav` | 取得音 | 星屑・花を取った時に1回 | |
| fairy_hurt | `assets/audio/se/fairy_hurt.wav` | 被弾音 | 敵に触れた時に1回 | |
| fairy_barrier | `assets/audio/se/fairy_barrier.wav` | バリア音 | まもりの羽根発動時に1回 | |
| fairy_goal | `assets/audio/se/fairy_goal.wav` | ゴール音 | 1500m到達時に1回 | |
| vampire_slash | `assets/audio/se/vampire_slash.wav` | 斬撃音 | 攻撃した時に1回 | |
| vampire_hit | `assets/audio/se/vampire_hit.wav` | 命中音 | 敵に当たった時に1回 | |
| vampire_hurt | `assets/audio/se/vampire_hurt.wav` | 被弾音 | 敵の攻撃を受けた時に1回 | |
| vampire_burst | `assets/audio/se/vampire_burst.wav` | 必殺音 | 紅月バースト発動時に1回 | |
| vampire_blood | `assets/audio/se/vampire_blood.wav` | 雫回収音 | 血の雫を回収した時に1回 | |

## 3D モデル

| スロット | パス | 用途 | 想定サイズ | アニメ（クリップ名） | 備考 |
|---|---|---|---|---|---|
| chaser | `assets/models/chaser.glb` | 追跡者（学校編では未登場） | 身長 約2.0m、原点は足元、正面 -Z | なし（呼吸・揺れはコード側） | 無ければ黒い体＋赤い目のダミー。表示スケール0.7・Y軸180度回転は `@export` で調整可。顔の造形は入れない（黒い影として扱う） |
| item_battery | `assets/models/item_battery.glb` | 床の乾電池 | 高さ約0.4m、原点は中心 | なし（回転・上下動はコード側） | 無ければ緑の円柱ダミー |
| item_drink | `assets/models/item_drink.glb` | 床のスタミナドリンク | 高さ約0.5m、原点は中心 | なし | 無ければ青い円柱ダミー |
| item_memo | `assets/models/item_memo.glb` | 床の日記の破片 | A4程度の紙、原点は中心 | なし | 無ければ白い板ダミー。本文は `horror_world.tscn` の Fragment1〜4 の `memo_body` で編集 |
| student | `assets/models/student.glb` | 校内の生徒 | 身長 約1.6m、原点は足元、正面 -Z | なし（歩行の上下動はコード側） | 無ければ制服色のダミー人物。台詞は `horror_world.tscn` の Student1〜9 の `dialogue` で編集 |
