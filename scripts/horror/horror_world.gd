extends Node3D
## 3D探索パート本体（学校編）。校舎・配置・HUDの見た目は horror_world.tscn 側、
## ここは進行ロジック（日記の破片、正門、生徒との会話、入力振り分け、一時停止）。
## 追跡者は現段階では未登場。出すタイミングが決まったら chaser_enabled を
## true にし、学校用の経路探索（find_path）を実装して有効化する。

signal game_finished(clear: bool)

@export var chaser_enabled := false  # 追跡者を出すかどうか（学校編では未登場）
@export var chaser_start_delay := 6.0
@export var danger_range := 10.0
@export var danger_max_alpha := 0.38
@export var flicker_distance := 6.5
@export var gate_warn_interval := 3.0
@export var touch_look_sensitivity := 0.005
@export var touch_look_max_delta := 80.0
@export var stick_zone_ratio := 0.4
@export var battery_boost_duration := 20.0
@export var floor_height := 3.6  # 1フロアの高さ（1階=0, 2階=3.6, 3階=7.2, 屋上=10.8）

## デバッグ用 明るさ切替（メニューのトグル）。通常値はシーンの Environment と一致させる。
@export_group("デバッグ明るさ")
@export var normal_ambient_color := Color(0.38, 0.3, 0.32)
@export_range(0.0, 4.0, 0.01) var normal_ambient_energy := 0.45
@export var bright_ambient_color := Color(0.75, 0.78, 0.85)
@export_range(0.0, 4.0, 0.01) var bright_ambient_energy := 1.6
@export var dark_ambient_color := Color(0.16, 0.17, 0.21)
@export_range(0.0, 4.0, 0.01) var dark_ambient_energy := 0.03

## アイテム定義（名前・説明は床アイテム側の @export が正。ここは使用可否とアイコン口）
const ITEM_DEFS := {
	"battery": {"usable": true, "icon": "res://assets/images/item_battery.png"},
	"drink": {"usable": true, "icon": "res://assets/images/item_drink.png"},
	"diary": {"usable": false, "icon": "res://assets/images/item_diary.png"},
	"frag": {"usable": false, "icon": "res://assets/images/item_memo.png"},
}
const ITEM_BUTTONS := {
	"battery": "BatteryButton", "drink": "DrinkButton", "diary": "DiaryButton",
	"frag1": "Frag1Button", "frag2": "Frag2Button",
	"frag3": "Frag3Button", "frag4": "Frag4Button",
}
const DIARY_TITLE := "日記の破れた紙"
const DIARY_BODY := "――こ……づ……き……\n\nその名前のところだけ、紙が破れて読めない。\n目覚めたとき、手に握っていた日記の1ページ。\n誰の日記なのかも、自分の名前も、思い出せない。"
const FRAGMENT_TOTAL := 4

var _finished := false
var _chaser_on := false
var _elapsed := 0.0
var _gate_warn := 0.0
var _flicker_t := 0.0
var _msg_t := 0.0
var _touch_mode := false
var _joy_touch := -1
var _look_touch := -1
var _look_last := Vector2.ZERO
var _debug := false
var _debug_bright := false  # デバッグ: 明るくする（暗くすると排他）
var _debug_dark := false  # デバッグ: 暗くする（明るくすると排他）
var _environment: Environment
var _counts := {"battery": 0, "drink": 0}
var _item_defs := {}  # item_id -> {name, desc}（拾った床アイテムから記録）
var _memos := {}  # memo_title -> 本文
var _selected := "diary"
var _floor_items: Array = []
var _near_item: Node3D = null
var _near_student: Node3D = null
var _students: Array = []
var _fragments := 0
var _ev_log: Array[String] = []

@onready var _player: CharacterBody3D = $Player
@onready var _chaser: CharacterBody3D = $Chaser
@onready var _gate: Node3D = $SchoolGate
@onready var _ceil_lights: Array = $School/CeilingLights.get_children()
@onready var _danger: ColorRect = $HUD/Danger
@onready var _objective: Label = $HUD/ObjectiveLabel
@onready var _msg: Label = $HUD/MessageLabel
@onready var _stamina_label: Label = $HUD/StaminaLabel
@onready var _help: Label = $HUD/HelpLabel
@onready var _joystick: Control = $HUD/Joystick
@onready var _light_btn: Button = $HUD/LightButton
@onready var _sprint_btn: Button = $HUD/SprintButton
@onready var _menu_btn: Button = $HUD/MenuButton
@onready var _pickup_btn: Button = $HUD/PickupButton
@onready var _boost_label: Label = $HUD/BoostLabel
@onready var _pc_prompt: Label = $HUD/PcPrompt
@onready var _debug_label: Label = $HUD/DebugLabel
@onready var _pause_layer: CanvasLayer = $HUD/PauseLayer
@onready var _world_environment: WorldEnvironment = $WorldEnvironment


## 位置がどの層か（0=1階, 1=2階, 2=3階, 3=屋上）。
func floor_of(pos: Vector3) -> int:
	return clampi(int(round(pos.y / floor_height)), 0, 3)


## 階段室（南西の吹き抜け）の中かどうか。追跡者有効化時の経路探索で使う。
func is_in_stair_zone(pos: Vector3) -> bool:
	return pos.x > -24.0 and pos.x < -12.0 and pos.z > 1.8 and pos.z < 10.8


## 追跡者用の経路探索。学校編では追跡者未登場のため未実装。
## 有効化するタイミングで、校舎（廊下・教室・階段）用のグラフをここに作る。
func find_path(_from_pos: Vector3, _to_pos: Vector3) -> Array[Vector3]:
	var result: Array[Vector3] = []
	return result


func _ready() -> void:
	# ワールド本体はメニュー操作（Pキー等）のため常時処理だが、ゲーム内の物は
	# 一時停止可能にしておく。これをしないと子が ALWAYS を継承してしまい、
	# メニューを開いても追跡者やタイマーが動き続ける（過去の不具合）。
	process_mode = Node.PROCESS_MODE_ALWAYS
	for child_name in ["School", "Player", "Chaser", "SchoolGate", "Items", "Students", "HUD"]:
		var child := get_node_or_null(child_name)
		if child != null:
			child.process_mode = Node.PROCESS_MODE_PAUSABLE
	# 明るさ切替で書き換えるため、シーン共有のリソースを複製して持つ
	# （最初から＝リロードでは通常の暗さに戻る）
	_environment = _world_environment.environment.duplicate()
	_world_environment.environment = _environment
	_apply_debug_brightness()
	_chaser.visible = chaser_enabled
	_chaser.active = false
	if chaser_enabled:
		_chaser.setup(self, _player)
		_chaser.caught.connect(func() -> void: _finish(false))
	_light_btn.pressed.connect(func() -> void: _player.toggle_flashlight())
	_sprint_btn.button_down.connect(func() -> void: _player.external_sprint = true)
	_sprint_btn.button_up.connect(func() -> void: _player.external_sprint = false)
	_menu_btn.pressed.connect(func() -> void: set_pause(true))
	_pickup_btn.pressed.connect(_interact_near)
	_floor_items = $Items.get_children()
	_memos[DIARY_TITLE] = DIARY_BODY
	_students = $Students.get_children()
	for item_id in ["battery", "drink", "diary", "frag1", "frag2", "frag3", "frag4"]:
		var btn: Button = $HUD/PauseLayer.get_node(ITEM_BUTTONS[item_id])
		btn.pressed.connect(_select_item.bind(item_id))
	$HUD/PauseLayer/UseButton.pressed.connect(_use_selected_item)
	_refresh_menu()
	$HUD/PauseLayer/ResumeButton.pressed.connect(func() -> void: set_pause(false))
	$HUD/PauseLayer/RestartButton.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene()
	)
	$HUD/PauseLayer/SensSlider.value_changed.connect(func(v: float) -> void:
		_player.look_scale = v
		$HUD/PauseLayer/SensLabel.text = "視点の速さ ×%.1f" % v
	)
	$HUD/PauseLayer/DebugButton.pressed.connect(func() -> void:
		_debug = not _debug
		_debug_label.visible = _debug
		$HUD/PauseLayer/DebugButton.text = "入力デバッグ: ON" if _debug else "入力デバッグ: OFF"
	)
	$HUD/PauseLayer/BrightButton.pressed.connect(func() -> void:
		set_debug_brightness(not _debug_bright, false)
	)
	$HUD/PauseLayer/DarkButton.pressed.connect(func() -> void:
		set_debug_brightness(false, not _debug_dark)
	)
	_refresh_debug_buttons()
	_touch_mode = DisplayServer.is_touchscreen_available()
	_apply_touch_mode()
	_update_objective()
	show_message("屋上から校舎へ降りて、日記の破片を探そう", 3.5)
	_audio_bgm("bgm_horror")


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


func _update_objective() -> void:
	_objective.text = "目標： 校内を探索して、日記の破片を探そう（%d/%d）" % [_fragments, FRAGMENT_TOTAL]


func show_message(text: String, dur: float) -> void:
	_msg.text = text
	_msg.modulate.a = 1.0
	_msg_t = dur


func _h_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _process(delta: float) -> void:
	if _finished or get_tree().paused:
		return
	_pc_prompt.visible = not _touch_mode and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED
	if _debug:
		_debug_label.text = "診断 FPS=%d joy指=%d look指=%d スティック=(%.2f,%.2f) 伝達=(%.2f,%.2f)\n速度=(%.1f,%.1f) 位置=(%.1f,%.1f) 床=%s\n入力履歴: %s" % [
			Engine.get_frames_per_second(), _joy_touch, _look_touch, _joystick.value.x, _joystick.value.y,
			_player.external_move.x, _player.external_move.y,
			_player.velocity.x, _player.velocity.z,
			_player.global_position.x, _player.global_position.z,
			str(_player.is_on_floor()), " ".join(_ev_log)]
	_elapsed += delta
	_player.external_move = _joystick.value
	if chaser_enabled and not _chaser_on and _elapsed > chaser_start_delay:
		_activate_chaser()
		show_message("……何か、近づいてくる！", 3.0)
	_gate_warn = maxf(_gate_warn - delta, 0.0)
	if _gate != null and not _gate.is_open \
			and _h_dist(_player.global_position, _gate.global_position) < _gate.interact_distance \
			and absf(_player.global_position.y - _gate.global_position.y) < 1.6:
		if _gate_warn <= 0.0:
			show_message(_gate.locked_message, 2.6)
			_gate_warn = gate_warn_interval
	if _chaser_on:
		var d := _player.global_position.distance_to(_chaser.global_position)
		_danger.color.a = clampf(1.0 - d / danger_range, 0.0, 1.0) * danger_max_alpha
		_player.flicker_target = d < flicker_distance
		var a := _audio()
		if a != null and a.has_method("play_loop_se"):
			var prox := clampf(1.0 - d / danger_range, 0.0, 1.0)
			a.play_loop_se("horror_heartbeat", lerpf(-40.0, -4.0, prox))
	_flicker_t -= delta
	if _flicker_t <= 0.0 and not _ceil_lights.is_empty():
		_flicker_t = randf_range(0.06, 0.5)
		var lamp: OmniLight3D = _ceil_lights[randi() % _ceil_lights.size()]
		lamp.light_energy = randf_range(0.42, 0.6)
	if _msg_t > 0.0:
		_msg_t -= delta
		_msg.modulate.a = clampf(_msg_t, 0.0, 1.0)
	_update_near_item()
	var boost_left: float = _player.get_boost_remaining()
	_boost_label.text = "ライト強化中 残り%d秒" % ceili(boost_left) if boost_left > 0.0 else ""
	var st: float = _player.get_stamina()
	var blocks := ""
	for i in 5:
		blocks += "●" if float(i) < st * 5.0 else "○"
	_stamina_label.text = "スタミナ " + blocks


func _activate_chaser() -> void:
	_chaser_on = true
	_chaser.active = true


func _finish(clear: bool) -> void:
	if _finished:
		return
	_finished = true
	_joy_touch = -1
	_look_touch = -1
	_joystick.release_touch()
	_chaser.active = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var a := _audio()
	if a != null and a.has_method("stop_loop_se"):
		a.stop_loop_se("horror_heartbeat")
	game_finished.emit(clear)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_P:
		if not _finished:
			set_pause(not get_tree().paused)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E:
		if not get_tree().paused and not _finished:
			_interact_near()
		return
	if event is InputEventScreenTouch:
		if event.pressed and not _touch_mode:
			_touch_mode = true
			_apply_touch_mode()
		_log_ev(("P" if event.pressed else "R") + str(event.index) + "@" + str(Vector2i(event.position)))
		if get_tree().paused or _finished:
			return
		if event.pressed:
			if _is_on_hud_button(event.position):
				return
			var border := get_viewport().get_visible_rect().size.x * stick_zone_ratio
			if event.position.x < border and _joy_touch == -1:
				_joy_touch = event.index
				_joystick.press_at(event.position)
			elif event.position.x >= border and _look_touch == -1:
				_look_touch = event.index
				_look_last = event.position
		else:
			if event.index == _joy_touch:
				_joy_touch = -1
				_joystick.release_touch()
			elif event.index == _look_touch:
				_look_touch = -1
	elif event is InputEventScreenDrag:
		_log_ev("D" + str(event.index))
		if get_tree().paused or _finished:
			return
		if event.index == _joy_touch:
			_joystick.drag_to(event.position)
		elif event.index == _look_touch:
			# Web実機では二本指のとき relative が混ざるため、位置差分で出す（旧作の対策を維持）
			var d: Vector2 = event.position - _look_last
			_look_last = event.position
			if d.length() > touch_look_max_delta:
				d = d.normalized() * touch_look_max_delta
			_player.apply_look(d, touch_look_sensitivity)
		elif _joy_touch == -1 and event.position.x < get_viewport().get_visible_rect().size.x * stick_zone_ratio:
			_joy_touch = event.index
			_joystick.press_at(event.position)
		elif _look_touch == -1 and event.position.x >= get_viewport().get_visible_rect().size.x * stick_zone_ratio \
				and not _is_on_hud_button(event.position):
			_look_touch = event.index
			_look_last = event.position


func _log_ev(s: String) -> void:
	_ev_log.append(s)
	while _ev_log.size() > 14:
		_ev_log.pop_front()


func _is_on_hud_button(pos: Vector2) -> bool:
	for b in [_sprint_btn, _light_btn, _menu_btn, _pickup_btn]:
		if b != null and b.visible and b.get_global_rect().has_point(pos):
			return true
	return false


func _apply_touch_mode() -> void:
	_joystick.visible = _touch_mode
	_light_btn.visible = _touch_mode
	_sprint_btn.visible = _touch_mode
	if _touch_mode:
		_help.text = "左: 移動　右ドラッグ: 視点　横画面がおすすめ"
		_pc_prompt.visible = false
	else:
		_help.text = "WASD移動 マウス視点 Shiftダッシュ Fライト E拾う"


## デバッグ用 明るさ切替。明るくする／暗くするは排他で、両方OFFが通常。
## メニューを閉じても状態は維持される（リロードで通常に戻る）。
func set_debug_brightness(bright: bool, dark: bool) -> void:
	_debug_bright = bright and not dark
	_debug_dark = dark and not bright
	_apply_debug_brightness()
	_refresh_debug_buttons()


func _apply_debug_brightness() -> void:
	if _environment == null:
		return
	if _debug_bright:
		_environment.ambient_light_color = bright_ambient_color
		_environment.ambient_light_energy = bright_ambient_energy
	elif _debug_dark:
		_environment.ambient_light_color = dark_ambient_color
		_environment.ambient_light_energy = dark_ambient_energy
	else:
		_environment.ambient_light_color = normal_ambient_color
		_environment.ambient_light_energy = normal_ambient_energy


func _refresh_debug_buttons() -> void:
	$HUD/PauseLayer/BrightButton.text = "明るくする: ON" if _debug_bright else "明るくする: OFF"
	$HUD/PauseLayer/DarkButton.text = "暗くする: ON" if _debug_dark else "暗くする: OFF"


func set_pause(v: bool) -> void:
	if v:
		_joy_touch = -1
		_look_touch = -1
		_joystick.release_touch()
		_pickup_btn.visible = false
		_refresh_menu()
	get_tree().paused = v
	_pause_layer.visible = v
	if v:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		# 心臓音ループと画面揺れも止める（再開時に _process が鳴らし直す）
		var a := _audio()
		if a != null and a.has_method("stop_loop_se"):
			a.stop_loop_se("horror_heartbeat")
		var cam := get_viewport().get_camera_3d()
		if cam != null:
			cam.h_offset = 0.0
			cam.v_offset = 0.0


## 近くの床アイテム／生徒を探してプロンプトを出し入れする。
func _update_near_item() -> void:
	_near_item = null
	var best := INF
	for item in _floor_items:
		if not is_instance_valid(item):
			continue
		var d := _h_dist(_player.global_position, item.global_position)
		if d < item.pickup_distance and d < best \
				and absf(_player.global_position.y - item.global_position.y) < 1.6:
			best = d
			_near_item = item
	_near_student = null
	var best_student := INF
	for student in _students:
		if not is_instance_valid(student):
			continue
		var d := _h_dist(_player.global_position, student.global_position)
		if d < student.talk_distance and d < best_student \
				and absf(_player.global_position.y - student.global_position.y) < 1.6:
			best_student = d
			_near_student = student
	if _near_item != null and (_near_student == null or best <= best_student):
		_pickup_btn.text = "%sを拾う" % _near_item.display_name
		_pickup_btn.visible = true
	elif _near_student != null:
		_pickup_btn.text = "生徒に話しかける"
		_pickup_btn.visible = true
	else:
		_pickup_btn.visible = false


## プロンプトボタン／Eキー: 近い方の対象に作用する（拾う／話しかける）。
func _interact_near() -> void:
	if _finished or get_tree().paused:
		return
	_update_near_item()
	if _near_item != null and _pickup_btn.visible and _pickup_btn.text.ends_with("を拾う"):
		_pickup_near_item()
	elif _near_student != null:
		_talk_near_student()


func _talk_near_student() -> void:
	if _near_student == null or not is_instance_valid(_near_student):
		return
	_near_student.talk(_player.global_position)
	_audio_se("horror_talk")
	show_message(_near_student.dialogue, 4.0)


func _pickup_near_item() -> void:
	if _near_item == null or not is_instance_valid(_near_item) or _finished:
		return
	var item: Node3D = _near_item
	_near_item = null
	_pickup_btn.visible = false
	_floor_items.erase(item)
	if item.item_id == "memo":
		_memos[item.memo_title] = item.memo_body
		_fragments += 1
		_selected = "frag" + item.memo_title.substr(item.memo_title.length() - 1)
		_update_objective()
	else:
		_counts[item.item_id] = int(_counts.get(item.item_id, 0)) + 1
		_selected = item.item_id
	_item_defs[item.item_id] = {"name": item.display_name, "desc": item.description}
	_audio_se("horror_pickup")
	if item.item_id == "memo" and _fragments >= FRAGMENT_TOTAL:
		show_message("日記の破片が全部そろった。……でも、名前だけが読めない", 4.0)
	elif item.item_id == "memo":
		show_message("%sを拾った（%d/%d）" % [item.display_name, _fragments, FRAGMENT_TOTAL], 2.6)
	else:
		show_message("%sを拾った" % item.display_name, 2.2)
	item.queue_free()
	_refresh_menu()


func _select_item(item_id: String) -> void:
	_selected = item_id
	_refresh_menu()


func _use_selected_item() -> void:
	if _selected == "battery" and int(_counts["battery"]) > 0:
		_counts["battery"] = int(_counts["battery"]) - 1
		_player.apply_flashlight_boost(battery_boost_duration)
		_audio_se("horror_item_use")
		show_message("乾電池を使った。ライトが明るくなった！", 2.5)
	elif _selected == "drink" and int(_counts["drink"]) > 0:
		_counts["drink"] = int(_counts["drink"]) - 1
		_player.restore_stamina()
		_audio_se("horror_item_use")
		show_message("スタミナドリンクを飲んだ。元気が出た！", 2.5)
	else:
		return
	_refresh_menu()


## メニューのアイテム一覧・詳細・目標表示を現在の所持状況に合わせる。
func _refresh_menu() -> void:
	_refresh_debug_buttons()
	var layer := $HUD/PauseLayer
	var rows := {
		"battery": "乾電池 ×%d" % int(_counts["battery"]),
		"drink": "スタミナドリンク ×%d" % int(_counts["drink"]),
		"diary": DIARY_TITLE,
		"frag1": "日記の破片1" if _memos.has("日記の破片1") else "日記の破片1（未取得）",
		"frag2": "日記の破片2" if _memos.has("日記の破片2") else "日記の破片2（未取得）",
		"frag3": "日記の破片3" if _memos.has("日記の破片3") else "日記の破片3（未取得）",
		"frag4": "日記の破片4" if _memos.has("日記の破片4") else "日記の破片4（未取得）",
	}
	for item_id in rows:
		var btn: Button = layer.get_node(ITEM_BUTTONS[item_id])
		btn.text = ("▶ " if item_id == _selected else "") + rows[item_id]
		var def_key: String = item_id
		if item_id.begins_with("frag"):
			def_key = "frag"
		var icon_path := str(ITEM_DEFS[def_key]["icon"])
		if ResourceLoader.exists(icon_path):
			btn.icon = load(icon_path)
	var title := ""
	var body := ""
	var usable := false
	if _selected == "diary":
		title = DIARY_TITLE
		body = DIARY_BODY
	elif _selected.begins_with("frag"):
		title = "日記の破片" + _selected.substr(4)
		body = str(_memos.get(title, "まだ拾っていない。校内のどこかに落ちているはずだ。"))
	else:
		var def: Dictionary = _item_defs.get(_selected, {})
		title = str(def.get("name", "乾電池" if _selected == "battery" else "スタミナドリンク"))
		body = str(def.get("desc", "まだ拾っていない。床に落ちている光る物を探そう。"))
		usable = int(_counts.get(_selected, 0)) > 0
	layer.get_node("DetailTitle").text = title
	layer.get_node("DetailLabel").text = body
	var use_btn: Button = layer.get_node("UseButton")
	use_btn.visible = _selected in ["battery", "drink"]
	use_btn.disabled = not usable
	use_btn.text = "使う" if usable else "持っていない"
	var goal := "目標： 校内を探索して、日記の破片を探そう（%d/%d）" % [_fragments, FRAGMENT_TOTAL]
	var controls := "操作： 左スティック移動／右ドラッグ視点／ダッシュ・ライトボタン／近づいて「拾う・話しかける」" \
		if _touch_mode else "操作： WASD移動／マウス視点／Shiftダッシュ／Fライト／E拾う・話しかける／Pメニュー"
	layer.get_node("ObjectiveHelp").text = goal + "\n" + controls
