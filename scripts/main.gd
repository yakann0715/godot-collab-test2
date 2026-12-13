extends Node
## 全体管理: 起動 → ゲームセレクト → 選んだゲームへ。
## ホラーはノベル導入（Dialogic）→フェード暗転→3D探索→結末画面。
## 各ゲームは独立シーンをインスタンス化するだけ。見た目は各 .tscn 側。

const NovelIntroScene := preload("res://scenes/horror/novel_intro.tscn")
const HorrorWorldScene := preload("res://scenes/horror/horror_world.tscn")
const SniperScene := preload("res://scenes/sniper/sniper_game.tscn")
const FairyScene := preload("res://scenes/fairy/fairy_game.tscn")
const VampireScene := preload("res://scenes/vampire/vampire_game.tscn")
const EndScreenScene := preload("res://scenes/common/end_screen.tscn")

@export var fade_seconds := 0.8

var _menu_layer: CanvasLayer
var _fade: ColorRect
var _current: Node
var _end: CanvasLayer


func _ready() -> void:
	_menu_layer = $MenuLayer
	_fade = $FadeLayer/Fade
	$MenuLayer/HorrorButton.pressed.connect(_start_horror)
	$MenuLayer/SniperButton.pressed.connect(func() -> void: _start_mini(SniperScene, "sniper"))
	$MenuLayer/FairyButton.pressed.connect(func() -> void: _start_mini(FairyScene, "fairy"))
	$MenuLayer/VampireButton.pressed.connect(func() -> void: _start_mini(VampireScene, "vampire"))
	_audio_bgm("bgm_menu")


func _audio() -> Node:
	return get_node_or_null("/root/AudioSlots")


func _audio_bgm(slot: String) -> void:
	var a := _audio()
	if a != null and a.has_method("play_bgm"):
		a.play_bgm(slot)


func _audio_se(slot: String) -> void:
	var a := _audio()
	if a != null and a.has_method("play_se"):
		a.play_se(slot)


func _clear_menu() -> void:
	_audio_se("ui_confirm")
	if _menu_layer != null:
		_menu_layer.queue_free()
		_menu_layer = null


# ---------------------------------------------------------------- ホラー
func _start_horror() -> void:
	_clear_menu()
	_current = NovelIntroScene.instantiate()
	add_child(_current)
	_current.finished.connect(_on_novel_finished)


func _on_novel_finished() -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, fade_seconds)
	tween.tween_callback(func() -> void:
		if is_instance_valid(_current):
			_current.queue_free()
		_current = HorrorWorldScene.instantiate()
		add_child(_current)
		_current.game_finished.connect(_on_horror_finished)
	)
	tween.tween_property(_fade, "color:a", 0.0, fade_seconds)


func _on_horror_finished(clear: bool) -> void:
	_audio_se("horror_clear" if clear else "horror_caught")
	_end = EndScreenScene.instantiate()
	add_child(_end)
	_end.setup(clear, "脱出成功！", "つかまった……",
		"鍵を開け、夜明け前の通りに飛び出した。\n背後で、引っかく音が遠ざかっていく――。" if clear
		else "暗闇に、手が届いた。\nもう一度、鍵を見つけて出口を目指そう。",
		false, 0.88, 0.92)
	# 旧仕様: ホラーの「もう一度遊ぶ」はメニューに戻る（シーン全体リロード）
	_end.retry_pressed.connect(func() -> void: get_tree().reload_current_scene())


# ---------------------------------------------------------------- ミニゲーム
func _start_mini(scene: PackedScene, kind: String) -> void:
	_clear_menu()
	_current = scene.instantiate()
	add_child(_current)
	_current.game_finished.connect(_on_mini_finished.bind(scene, kind))


func _on_mini_finished(clear: bool, score: int, scene: PackedScene, kind: String) -> void:
	var titles := {
		"sniper": ["作戦完了！", "作戦失敗……",
			"全ウェーブの敵ドローンを撃破した！", "ガンナーは倒れてしまった……"],
		"fairy": ["ゴール到着！", "墜落……",
			"妖精は星屑の風に乗って、花の谷へたどり着いた！", "妖精の羽根は力尽きてしまった……"],
		"vampire": ["夜宴制覇！", "夜明け……",
			"吸血鬼少女は全ての敵を薙ぎ払い、紅い月の下で微笑んだ。", "吸血鬼少女は倒れてしまった……"],
	}
	var t: Array = titles[kind]
	_end = EndScreenScene.instantiate()
	add_child(_end)
	_end.setup(clear, t[0], t[1], (t[2] if clear else t[3]) + "\nSCORE %d" % score,
		true, 0.82, 0.9)
	_end.retry_pressed.connect(func() -> void:
		_end.queue_free()
		if is_instance_valid(_current):
			_current.queue_free()
		_start_mini(scene, kind)
	)
	_end.menu_pressed.connect(func() -> void: get_tree().reload_current_scene())
