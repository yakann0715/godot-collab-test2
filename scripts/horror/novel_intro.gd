extends CanvasLayer
## ノベル導入。文面は Dialogic タイムライン（dialogic/timelines/horror_intro.dtl）。
## 背景（ドアのシルエット・タイトル）は novel_intro.tscn の子ノード。
## 6行目の揺れはタイムラインの [signal arg="shake"] で受ける。

signal finished

@export var timeline_path := "res://dialogic/timelines/horror_intro.dtl"
@export var background_image_path := "res://assets/images/horror_intro_background.png"

var _done := false

@onready var _bg: ColorRect = $Bg
@onready var _bg_image: TextureRect = $BgImage


func _ready() -> void:
	layer = -1
	if ResourceLoader.exists(background_image_path):
		_bg_image.texture = load(background_image_path)
		_bg_image.visible = true
		$Door.visible = false
		$DoorLight.visible = false
	var dialogic := get_node_or_null("/root/Dialogic")
	if dialogic == null:
		finished.emit()
		return
	dialogic.signal_event.connect(_on_dialogic_signal)
	dialogic.timeline_ended.connect(_on_timeline_ended)
	dialogic.start(timeline_path)


## タップで進める。Dialogic の入力はマウス/キー/パッドのみで
## InputEventScreenTouch を扱わず、本プロジェクトは
## emulate_mouse_from_touch=false のため、タップをここで橋渡しする。
## （旧ノベルも画面タップで進む仕様だった）
func _input(event: InputEvent) -> void:
	if _done:
		return
	if event is InputEventScreenTouch and event.pressed:
		var dialogic := get_node_or_null("/root/Dialogic")
		if dialogic != null:
			dialogic.Inputs.handle_input()


func _on_dialogic_signal(argument: Variant) -> void:
	if str(argument) == "shake":
		var base := _bg.position
		var tween := create_tween()
		for offset in [6.0, -6.0, 4.0, -4.0, 0.0]:
			tween.tween_property(_bg, "position:x", base.x + offset, 0.05)


func _on_timeline_ended() -> void:
	if _done:
		return
	_done = true
	var dialogic := get_node_or_null("/root/Dialogic")
	if dialogic != null:
		if dialogic.signal_event.is_connected(_on_dialogic_signal):
			dialogic.signal_event.disconnect(_on_dialogic_signal)
		if dialogic.timeline_ended.is_connected(_on_timeline_ended):
			dialogic.timeline_ended.disconnect(_on_timeline_ended)
	finished.emit()
