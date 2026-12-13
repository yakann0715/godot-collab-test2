extends Node3D
## 3D探索パート本体。迷路・配置・HUDの見た目は horror_world.tscn 側、
## ここは進行ロジック（追跡者開始、鍵、出口、接近演出、入力振り分け、一時停止）。
## 迷路マップ文字列は経路探索用。壁の配置はシーン側と一致させること。

signal game_finished(clear: bool)

@export var cell_size := 3.0
@export var cols := 19
@export var rows := 15
@export var chaser_start_delay := 6.0
@export var danger_range := 10.0
@export var danger_max_alpha := 0.38
@export var flicker_distance := 6.5
@export var exit_warn_interval := 2.6
@export var touch_look_sensitivity := 0.005
@export var touch_look_max_delta := 80.0
@export var stick_zone_ratio := 0.4

const MAP: Array[String] = [
	"###################",
	"#S....#.......#...#",
	"#.##..#..###..#.#.#",
	"#..#.....#....#.#.#",
	"#..#.###.#.####.#.#",
	"#....#...#......#.#",
	"####.#.#####.##.#.#",
	"#......#...#....#.#",
	"#.######.#.######.#",
	"#.#......#......#.#",
	"#.#.##########..#.#",
	"#.#..........#..#.#",
	"#.####.#####.#.##.#",
	"#K...#.....C....E.#",
	"###################",
]

var _has_key := false
var _finished := false
var _chaser_on := false
var _elapsed := 0.0
var _exit_warn := 0.0
var _flicker_t := 0.0
var _msg_t := 0.0
var _touch_mode := false
var _joy_touch := -1
var _look_touch := -1
var _look_last := Vector2.ZERO
var _debug := false
var _ev_log: Array[String] = []

@onready var _player: CharacterBody3D = $Player
@onready var _chaser: CharacterBody3D = $Chaser
@onready var _key_node: Node3D = $KeyItem
@onready var _exit: Node3D = $ExitDoor
@onready var _ceil_lights: Array = $Maze/CeilingLights.get_children()
@onready var _danger: ColorRect = $HUD/Danger
@onready var _objective: Label = $HUD/ObjectiveLabel
@onready var _msg: Label = $HUD/MessageLabel
@onready var _stamina_label: Label = $HUD/StaminaLabel
@onready var _help: Label = $HUD/HelpLabel
@onready var _joystick: Control = $HUD/Joystick
@onready var _light_btn: Button = $HUD/LightButton
@onready var _sprint_btn: Button = $HUD/SprintButton
@onready var _pause_btn: Button = $HUD/PauseButton
@onready var _pc_prompt: Label = $HUD/PcPrompt
@onready var _debug_label: Label = $HUD/DebugLabel
@onready var _pause_layer: CanvasLayer = $HUD/PauseLayer


func cell_to_world(cx: int, cz: int) -> Vector3:
	return Vector3((float(cx) - cols / 2.0 + 0.5) * cell_size, 0.0,
		(float(cz) - rows / 2.0 + 0.5) * cell_size)


func world_to_cell(p: Vector3) -> Vector2i:
	var cx := clampi(int(floor(p.x / cell_size + cols / 2.0)), 0, cols - 1)
	var cz := clampi(int(floor(p.z / cell_size + rows / 2.0)), 0, rows - 1)
	return Vector2i(cx, cz)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var astar := AStarGrid2D.new()
	astar.region = Rect2i(0, 0, cols, rows)
	astar.cell_size = Vector2(1, 1)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for cz in rows:
		for cx in cols:
			if MAP[cz][cx] == "#":
				astar.set_point_solid(Vector2i(cx, cz), true)
	_chaser.setup(self, astar, _player)
	_chaser.caught.connect(func() -> void: _finish(false))
	_light_btn.pressed.connect(func() -> void: _player.toggle_flashlight())
	_sprint_btn.button_down.connect(func() -> void: _player.external_sprint = true)
	_sprint_btn.button_up.connect(func() -> void: _player.external_sprint = false)
	_pause_btn.pressed.connect(func() -> void: set_pause(true))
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
		$HUD/PauseLayer/DebugButton.text = "入力デバッグ表示: ON" if _debug else "入力デバッグ表示: OFF"
	)
	_touch_mode = DisplayServer.is_touchscreen_available()
	_apply_touch_mode()
	_update_objective()
	show_message("出口の鍵を探そう", 3.5)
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
	_objective.text = "目標： 出口まで逃げ切れ！" if _has_key else "目標： 出口の鍵を探そう"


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
	if not _chaser_on and _elapsed > chaser_start_delay:
		_activate_chaser()
		show_message("……何か、近づいてくる！", 3.0)
	if _key_node != null and is_instance_valid(_key_node):
		if _h_dist(_player.global_position, _key_node.global_position) < _key_node.pickup_distance:
			_collect_key()
	_exit_warn = maxf(_exit_warn - delta, 0.0)
	if _h_dist(_player.global_position, _exit.global_position) < _exit.clear_distance:
		if _has_key:
			_finish(true)
			return
		elif _exit_warn <= 0.0:
			show_message("出口の鍵が必要だ", 1.6)
			_exit_warn = exit_warn_interval
	if _chaser_on:
		var d := _h_dist(_player.global_position, _chaser.global_position)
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
		lamp.light_energy = randf_range(0.15, 0.6)
	if _msg_t > 0.0:
		_msg_t -= delta
		_msg.modulate.a = clampf(_msg_t, 0.0, 1.0)
	var st: float = _player.get_stamina()
	var blocks := ""
	for i in 5:
		blocks += "●" if float(i) < st * 5.0 else "○"
	_stamina_label.text = "スタミナ " + blocks


func _activate_chaser() -> void:
	_chaser_on = true
	_chaser.active = true


func _collect_key() -> void:
	_has_key = true
	_key_node.queue_free()
	_key_node = null
	_exit.set_open()
	_chaser.speed = _chaser.speed_after_key
	if not _chaser_on:
		_activate_chaser()
	_audio_se("horror_key")
	show_message("出口の鍵を手に入れた！　出口へ急げ！", 3.5)
	_update_objective()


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
	for b in [_sprint_btn, _light_btn, _pause_btn]:
		if b != null and b.visible and b.get_global_rect().has_point(pos):
			return true
	return false


func _apply_touch_mode() -> void:
	_joystick.visible = _touch_mode
	_light_btn.visible = _touch_mode
	_sprint_btn.visible = _touch_mode
	if _touch_mode:
		_help.text = "左側タッチ: 移動スティック　右側ドラッグ: 視点　横画面がおすすめ"
		_pc_prompt.visible = false
	else:
		_help.text = "WASD: 移動　マウス: 視点　Shift: ダッシュ　F: ライト　P: 一時停止"


func set_pause(v: bool) -> void:
	if v:
		_joy_touch = -1
		_look_touch = -1
		_joystick.release_touch()
	get_tree().paused = v
	_pause_layer.visible = v
	if v:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
