extends Node2D
## ミニゲーム『妖精の空翔び』本体（強制スクロール避けアクション）。
## 親はこのシーンをインスタンス化して表示するだけ。終了は game_finished で知らせる。
## 見た目は各独立シーン（妖精/敵4種/アイテム/背景層/HUD/スパーク）に分かれており、
## 数値は @export、出現位置は Marker2D、判定半径は各シーンの CollisionShape2D が正。
## 音は /root/AudioSlots があれば呼ぶ（無ければ無音）。

signal game_finished(clear: bool, score: int)

# ---------------------------------------------------------------- 調整値（初期値は旧数値）
@export_group("進行")
@export var goal_distance := 1500.0
@export var base_speed := 55.0 ## 開始時の進行速度 m/秒
@export var speed_per_meter := 0.05 ## 距離1mごとの速度上昇
@export var max_speed := 135.0 ## 速度上限（旧仕様どおりゴール前に届かない）
@export var scroll_factor := 4.2 ## 進行速度→スクロール px/秒 の倍率
@export var announce_distances: Array[float] = [500.0, 1000.0]

@export_group("妖精")
@export var max_hearts := 3
@export var move_speed := 430.0 ## キーボード移動 px/秒
@export var drag_speed := 1500.0 ## ドラッグ追従の上限 px/秒
@export var move_bounds := Rect2(64, 64, 476, 556) ## x64〜540, y64〜620
@export var invuln_time := 2.0 ## 被弾後の無敵秒数
@export var trail_interval := 0.09

@export_group("まもりの羽根（バリア）")
@export var barrier_duration := 2.5
@export var barrier_cooldown := 14.0 ## 発動時点から数える再使用までの秒数
@export var barrier_extra_radius := 24.0 ## 敵を弾く判定の上乗せ px
@export var barrier_kill_score := 20

@export_group("敵")
@export var enemy_scenes: Array[PackedScene] = [] ## [カラス, コウモリ, 嵐雲, ハチ]
@export_range(0.0, 1.0) var crow_probability := 0.38
@export_range(0.0, 1.0) var bat_probability := 0.24
@export_range(0.0, 1.0) var cloud_probability := 0.18
## ハチの確率は残り（旧値20%）。
@export var enemy_first_delay := 1.0
@export var enemy_interval_start := 1.15
@export var enemy_interval_end := 0.58
@export var enemy_interval_rand_min := 0.85
@export var enemy_interval_rand_max := 1.2
@export var enemy_despawn_x := -70.0

@export_group("アイテム・スコア")
@export var pickup_scenes: Array[PackedScene] = [] ## [星屑, 花]
@export var pickup_first_delay := 2.2
@export var pickup_interval_min := 2.4
@export var pickup_interval_max := 3.6
@export var pickup_despawn_x := -50.0
@export var star_score := 50
@export var flower_bonus := 20
@export var combo_step_score := 10 ## コンボ1段ごとの上乗せ
@export var combo_window := 4.0 ## コンボが途切れるまでの秒数
@export var combo_bonus_every := 5
@export var combo_bonus := 100
@export var clear_bonus := 500

@export_group("入力・演出")
@export var spark_scene: PackedScene
@export var button_exclusion := Vector2(280, 130) ## 右下バリアボタン付近をドラッグ対象にしない範囲

# ---------------------------------------------------------------- 状態
var _hearts := 3
var _dist := 0.0
var _bonus := 0
var _score := 0
var _combo := 0
var _combo_t := 0.0
var _invuln_t := 0.0
var _barrier_t := 0.0
var _feather_cd := 0.0
var _scroll := 0.0
var _spawn_t := 1.0
var _pickup_t := 2.2
var _trail_t := 0.0
var _finished := false
var _time := 0.0
var _touch_mode := false
var _drag_index := -1
var _drag_target := Vector2.INF
var _announced: Array = []
var _enemies: Array = []
var _pickups: Array = []
var _sparks: Array = []

@onready var _background: Node2D = $Background
@onready var _actors: Node2D = $Actors
@onready var _fairy: Area2D = $Fairy
@onready var _spark_layer: Node2D = $Sparks
@onready var _hud: CanvasLayer = $HUD
@onready var _fairy_start: Marker2D = $Markers/FairyStart
@onready var _enemy_spawn_top: Marker2D = $Markers/EnemySpawnTop
@onready var _enemy_spawn_bottom: Marker2D = $Markers/EnemySpawnBottom
@onready var _pickup_spawn_top: Marker2D = $Markers/PickupSpawnTop
@onready var _pickup_spawn_bottom: Marker2D = $Markers/PickupSpawnBottom


func _ready() -> void:
	_touch_mode = DisplayServer.is_touchscreen_available()
	_hearts = max_hearts
	_spawn_t = enemy_first_delay
	_pickup_t = pickup_first_delay
	_fairy.position = _fairy_start.position
	_hud.set_touch_mode(_touch_mode)
	_hud.barrier_pressed.connect(activate_barrier)
	_play_bgm("bgm_fairy")
	_update_hud()
	_hud.show_banner("妖精の空翔び スタート！")


# ---------------------------------------------------------------- 音（スロット）
func _audio_slots() -> Node:
	return get_node_or_null("/root/AudioSlots")


func _play_bgm(slot_name: String) -> void:
	var audio := _audio_slots()
	if audio != null and audio.has_method("play_bgm"):
		audio.call("play_bgm", slot_name)


func _play_se(slot_name: String) -> void:
	var audio := _audio_slots()
	if audio != null and audio.has_method("play_se"):
		audio.call("play_se", slot_name)


# ---------------------------------------------------------------- HUD
func _update_hud() -> void:
	_hud.set_hearts(_hearts)
	_score = int(_dist) + _bonus
	_hud.set_score(_score)
	_hud.set_distance(_dist, goal_distance)
	_hud.set_combo(_combo)
	if _barrier_t > 0.0:
		_hud.set_state_text("バリア展開中！")
	elif _feather_cd > 0.0:
		_hud.set_state_text("まもりの羽根 回復まで %d秒" % int(ceil(_feather_cd)))
	else:
		_hud.set_state_text("まもりの羽根 使用可能！")


# ---------------------------------------------------------------- 速度・スポーン
func _speed_mps() -> float:
	return minf(base_speed + _dist * speed_per_meter, max_speed)


func _scroll_px() -> float:
	return _speed_mps() * scroll_factor


func _pick_enemy_kind() -> int:
	var roll := randf()
	if roll < crow_probability:
		return 0
	if roll < crow_probability + bat_probability:
		return 1
	if roll < crow_probability + bat_probability + cloud_probability:
		return 2
	return 3


func _spawn_enemy() -> void:
	var kind := _pick_enemy_kind()
	var enemy: Area2D = enemy_scenes[kind].instantiate()
	_actors.add_child(enemy)
	var y := randf_range(_enemy_spawn_top.position.y, _enemy_spawn_bottom.position.y)
	enemy.setup(Vector2(_enemy_spawn_top.position.x, y), randf() * 6.28)
	_enemies.append(enemy)


func _spawn_pickup() -> void:
	var pickup: Area2D = pickup_scenes[randi() % pickup_scenes.size()].instantiate()
	_actors.add_child(pickup)
	var y := randf_range(_pickup_spawn_top.position.y, _pickup_spawn_bottom.position.y)
	pickup.setup(Vector2(_pickup_spawn_top.position.x, y), randf() * 6.28)
	_pickups.append(pickup)


func _spawn_spark(pos: Vector2, size_scale: float, color: Color) -> void:
	var spark: Node2D = spark_scene.instantiate()
	_spark_layer.add_child(spark)
	spark.setup(pos, size_scale, color)
	_sparks.append(spark)


# ---------------------------------------------------------------- 公開API
func activate_barrier() -> void:
	if _finished or _barrier_t > 0.0 or _feather_cd > 0.0:
		return
	_barrier_t = barrier_duration
	_feather_cd = barrier_cooldown
	_play_se("fairy_barrier")
	_spawn_spark(_fairy.position, 1.6, Color(0.6, 0.9, 1))
	_update_hud()


func _damage_fairy() -> void:
	if _finished:
		return
	_hearts -= 1
	_invuln_t = invuln_time
	_combo = 0
	_play_se("fairy_hurt")
	_hud.flash_damage()
	_spawn_spark(_fairy.position, 1.5, Color(1, 0.4, 0.4))
	_update_hud()
	if _hearts <= 0:
		_hearts = 0
		_finish(false)


func _collect(pickup: Area2D) -> void:
	_combo += 1
	_combo_t = combo_window
	var gain := star_score + combo_step_score * (_combo - 1)
	if pickup.is_flower:
		gain += flower_bonus
	_bonus += gain
	_play_se("fairy_item")
	if _combo > 0 and _combo % combo_bonus_every == 0:
		_bonus += combo_bonus
		_hud.show_banner("コンボ ×%d！ ボーナス+%d" % [_combo, combo_bonus])
	_spawn_spark(pickup.position, 1.1,
		Color(1, 0.6, 0.8) if pickup.is_flower else Color(1, 0.9, 0.4))
	pickup.queue_free()
	_pickups.erase(pickup)
	_update_hud()


func _finish(clear: bool) -> void:
	if _finished:
		return
	_finished = true
	if clear:
		_bonus += clear_bonus
		_play_se("fairy_goal")
	_score = int(_dist) + _bonus
	game_finished.emit(clear, _score)


# ---------------------------------------------------------------- 入力
func _in_button_corner(pos: Vector2) -> bool:
	var vp := get_viewport().get_visible_rect().size
	return pos.x > vp.x - button_exclusion.x and pos.y > vp.y - button_exclusion.y


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touch_mode = true
			if _in_button_corner(st.position):
				return
			_drag_index = st.index
			_drag_target = st.position
		elif st.index == _drag_index:
			_drag_index = -1
			_drag_target = Vector2.INF
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _drag_index:
			# 指の現在位置そのものを目標にする（relative は使わない）
			_drag_target = sd.position
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _in_button_corner(mb.position):
				return # バリアボタン付近はドラッグ開始しない
			if mb.pressed:
				_drag_index = 999
				_drag_target = mb.position
			elif _drag_index == 999:
				_drag_index = -1
				_drag_target = Vector2.INF
	elif event is InputEventMouseMotion and _drag_index == 999:
		_drag_target = (event as InputEventMouseMotion).position
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo and k.keycode == KEY_SPACE:
			activate_barrier()


# ---------------------------------------------------------------- 毎フレーム
func _process(delta: float) -> void:
	_time += delta
	_hud.update_flash(delta)
	_background.set_scroll_state(_scroll, _time)
	var blinking := _invuln_t > 0.0 and int(_time * 10.0) % 2 == 0
	_fairy.update_visual(_time, blinking)
	_fairy.set_barrier_active(_barrier_t > 0.0, _time)
	if _finished:
		return

	# 距離とスクロール
	_dist += _speed_mps() * delta
	_scroll += _scroll_px() * delta
	for th in announce_distances:
		if _dist >= th and not _announced.has(th):
			_announced.append(th)
			_hud.show_banner("スピードアップ！")
	if _dist >= goal_distance:
		_dist = goal_distance
		_finish(true)
		_update_hud()
		return

	# タイマー類
	_invuln_t = maxf(0.0, _invuln_t - delta)
	_barrier_t = maxf(0.0, _barrier_t - delta)
	_feather_cd = maxf(0.0, _feather_cd - delta)
	if _combo_t > 0.0:
		_combo_t -= delta
		if _combo_t <= 0.0:
			_combo = 0
			_update_hud()

	_move_fairy(delta)

	# 軌跡の星屑
	_trail_t -= delta
	if _trail_t <= 0.0:
		_trail_t = trail_interval
		_spawn_spark(_fairy.position + Vector2(-26, 6), 0.55, Color(0.8, 0.95, 1))

	# スポーン
	_spawn_t -= delta
	if _spawn_t <= 0.0:
		_spawn_t = lerpf(enemy_interval_start, enemy_interval_end, _dist / goal_distance) \
			* randf_range(enemy_interval_rand_min, enemy_interval_rand_max)
		_spawn_enemy()
	_pickup_t -= delta
	if _pickup_t <= 0.0:
		_pickup_t = randf_range(pickup_interval_min, pickup_interval_max)
		_spawn_pickup()

	_update_enemies(delta)
	_update_pickups(delta)
	_update_sparks(delta)
	_update_hud()


func _move_fairy(delta: float) -> void:
	var vel := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		vel.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		vel.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		vel.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		vel.y += 1.0
	var pos := _fairy.position
	if vel != Vector2.ZERO:
		pos += vel.normalized() * move_speed * delta
		_drag_target = Vector2.INF
	elif _drag_target != Vector2.INF:
		var to := _drag_target - pos
		var step := drag_speed * delta
		pos += to if to.length() <= step else to.normalized() * step
	pos.x = clampf(pos.x, move_bounds.position.x, move_bounds.position.x + move_bounds.size.x)
	pos.y = clampf(pos.y, move_bounds.position.y, move_bounds.position.y + move_bounds.size.y)
	_fairy.position = pos


func _update_enemies(delta: float) -> void:
	for enemy in _enemies.duplicate():
		enemy.step(delta, _scroll_px(), _time, _fairy.position.y)
		if enemy.position.x < enemy_despawn_x:
			enemy.queue_free()
			_enemies.erase(enemy)
			continue
		var rr: float = enemy.hit_radius() + _fairy.hit_radius()
		var dist_to_fairy: float = enemy.position.distance_to(_fairy.position)
		if _barrier_t > 0.0 and dist_to_fairy < rr + barrier_extra_radius:
			_bonus += barrier_kill_score
			_spawn_spark(enemy.position, 1.2, Color(0.6, 0.9, 1))
			enemy.queue_free()
			_enemies.erase(enemy)
			_update_hud()
		elif _invuln_t <= 0.0 and dist_to_fairy < rr:
			_damage_fairy()
			enemy.queue_free()
			_enemies.erase(enemy)


func _update_pickups(delta: float) -> void:
	for pickup in _pickups.duplicate():
		pickup.step(delta, _scroll_px(), _time)
		if pickup.position.x < pickup_despawn_x:
			pickup.queue_free()
			_pickups.erase(pickup)
		elif pickup.position.distance_to(_fairy.position) \
				< pickup.hit_radius() + _fairy.hit_radius():
			_collect(pickup)


func _update_sparks(delta: float) -> void:
	for spark in _sparks.duplicate():
		if not spark.step(delta, _scroll_px()):
			spark.queue_free()
			_sparks.erase(spark)
