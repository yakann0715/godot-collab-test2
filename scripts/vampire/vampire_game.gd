extends Node2D
## ミニゲーム『吸血鬼少女の夜宴』本体（ロジックのみ。描画は各Artシーン、HUDはhud.tscn）。
## 親はこのシーンをインスタンス化して表示し、game_finished を受け取るだけ。
## 操作: PC=WASD/矢印で移動、J/クリックで攻撃、Shift/Kでダッシュ、Lで必殺。
## タッチ=左側バーチャルスティック＋攻撃/ダッシュ/必殺ボタン。

signal game_finished(clear: bool, score: int)

const HUNTER_SCENE: PackedScene = preload("res://scenes/vampire/enemy_hunter.tscn")
const GHOST_SCENE: PackedScene = preload("res://scenes/vampire/enemy_ghost.tscn")
const KNIGHT_SCENE: PackedScene = preload("res://scenes/vampire/enemy_knight.tscn")
const SHARD_SCENE: PackedScene = preload("res://scenes/vampire/blood_shard.tscn")
const SLASH_SCENE: PackedScene = preload("res://scenes/vampire/slash_fx.tscn")
const SPARK_SCENE: PackedScene = preload("res://scenes/vampire/spark_fx.tscn")
const BAT_SCENE: PackedScene = preload("res://scenes/vampire/bat_fx.tscn")

@export_group("アリーナ")
@export var arena: Rect2 = Rect2(56, 128, 1168, 540)
@export var player_clamp_left: float = 26.0
@export var player_clamp_right: float = 26.0
@export var player_clamp_top: float = 56.0
@export var player_clamp_bottom: float = 4.0
@export var enemy_clamp_x: float = 18.0
@export var enemy_clamp_top: float = 44.0
@export var enemy_clamp_bottom: float = 2.0

@export_group("ウェーブ")
## ウェーブごとの敵総数（要素数がウェーブ数）。
@export var wave_counts: PackedInt32Array = PackedInt32Array([5, 7, 9, 11, 13])
## ウェーブごとの出現間隔（秒）。
@export var wave_intervals: PackedFloat32Array = PackedFloat32Array([1.6, 1.4, 1.2, 1.05, 0.9])
## ウェーブごとの狩人の出現確率。
@export var hunter_probs: PackedFloat32Array = PackedFloat32Array([1.0, 0.6, 0.45, 0.42, 0.35])
## ウェーブごとの幽霊の出現確率。
@export var ghost_probs: PackedFloat32Array = PackedFloat32Array([0.0, 0.4, 0.55, 0.4, 0.35])
## ウェーブごとの聖騎士の出現確率。
@export var knight_probs: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 0.0, 0.18, 0.3])
@export_range(1, 30) var max_concurrent_enemies: int = 10
@export var start_delay: float = 1.0 ## 開始バナーからWAVE1まで
@export var first_spawn_delay: float = 0.4 ## ウェーブ開始から最初の出現まで
@export var wave_clear_banner_time: float = 1.6 ## クリアバナー表示〜次ウェーブ開始
@export var wave_clear_bonus: int = 250
@export var clear_bonus: int = 500

@export_group("プレイヤー")
@export var max_hp: int = 100
@export var move_speed: float = 305.0
@export var attack_cooldown: float = 0.38
@export var attack_damage: int = 1
@export var attack_range: float = 112.0 ## 判定距離（敵半径を加算）
@export var attack_back: float = 34.0 ## 後方何pxまで当たるか
@export var attack_y_scale: float = 1.4 ## 縦方向の判定換算倍率
@export var knockback_x: float = 150.0
@export var knockback_y_factor: float = 0.6
@export var dash_speed: float = 950.0
@export var dash_time: float = 0.16
@export var dash_cooldown: float = 0.9
@export var dash_invuln: float = 0.26
@export var hurt_invuln: float = 0.6
@export var combo_window: float = 2.5
@export var hit_score: int = 10 ## 命中した攻撃1回につき（複数命中でも1回分）
@export var kill_score: int = 100

@export_group("敵")
@export var enemy_speed_variation: float = 0.1 ## 速度の個体差 ±この割合
@export var approach_y_scale: float = 1.25 ## 接近判定の縦換算倍率
@export var approach_extra: float = 24.0 ## 敵半径+この距離より遠い間だけ接近
@export var enemy_attack_interval: float = 1.0
@export var enemy_first_attack_min: float = 0.3
@export var enemy_first_attack_max: float = 0.8
@export var separation_slack: float = 14.0 ## 分離の最小距離 = 半径和 - この値
@export var separation_push: float = 0.4
@export var enemy_flash_decay: float = 5.0
@export var ghost_hover_offset: float = 6.0 ## 幽霊の表示を上にずらす量

@export_group("血の雫・必殺")
@export_range(0, 5) var knight_drops: int = 2
@export_range(0.0, 1.0) var drop_chance: float = 0.75
@export var shard_magnet_range: float = 140.0
@export var shard_magnet_speed: float = 340.0
@export var shard_pickup_range: float = 30.0
@export var shard_heal: int = 4
@export var shard_gauge_gain: float = 25.0
@export var shard_score: int = 10
@export var gauge_max: float = 100.0
@export var special_damage: int = 3

@export_group("エフェクト時間")
@export var slash_duration: float = 0.18
@export var spark_duration: float = 0.3

@onready var _background: Node2D = $Background
@onready var _heroine: Node2D = $Heroine
@onready var _enemies_root: Node2D = $Enemies
@onready var _shards_root: Node2D = $Shards
@onready var _fx_root: Node2D = $Fx
@onready var _hud: CanvasLayer = $Hud
@onready var _player_start: Marker2D = $Markers/PlayerStart
@onready var _spawn_left_top: Marker2D = $Markers/SpawnLeftTop
@onready var _spawn_left_bottom: Marker2D = $Markers/SpawnLeftBottom
@onready var _spawn_right_top: Marker2D = $Markers/SpawnRightTop
@onready var _spawn_right_bottom: Marker2D = $Markers/SpawnRightBottom
@onready var _spawn_top_left: Marker2D = $Markers/SpawnTopLeft
@onready var _spawn_top_right: Marker2D = $Markers/SpawnTopRight
@onready var _spawn_bottom_left: Marker2D = $Markers/SpawnBottomLeft
@onready var _spawn_bottom_right: Marker2D = $Markers/SpawnBottomRight

var _player_pos := Vector2(640, 420)
var _facing := 1
var _hp := 100
var _score := 0
var _gauge := 0.0
var _combo := 0
var _combo_t := 0.0
var _atk_cd := 0.0
var _atk_anim := 0.0
var _dash_t := 0.0
var _dash_cd := 0.0
var _dash_dir := Vector2.RIGHT
var _invuln_t := 0.0
var _walk_phase := 0.0
var _wave := -1
var _spawn_left := 0
var _spawn_t := 0.0
var _between_t := 1.0
var _wave_clear_wait := false
var _finished := false
var _time := 0.0
var _touch_mode := false
var _last_touch_msec := -10000
var _joy_index := -1
var _joy_origin := Vector2.ZERO
var _joy_vec := Vector2.ZERO
var _btn_attack := false
var _enemies: Array = []
var _shards: Array = []
var _sparks: Array = []
var _bats: Array = []
var _slashes: Array = []


func _ready() -> void:
	_touch_mode = DisplayServer.is_touchscreen_available()
	_hp = max_hp
	_between_t = start_delay
	_player_pos = _player_start.position
	_heroine.position = _player_pos
	_hud.attack_button_down.connect(func() -> void: _btn_attack = true)
	_hud.attack_button_up.connect(func() -> void: _btn_attack = false)
	_hud.dash_pressed.connect(try_dash)
	_hud.special_pressed.connect(use_special)
	_hud.set_help(_touch_mode)
	_update_hud()
	_hud.show_banner("吸血鬼少女の夜宴 スタート！")
	_play_bgm("bgm_vampire")


# ---------------------------------------------------------------- 音（無ければ無音）
func _audio() -> Node:
	return get_node_or_null("/root/AudioSlots")


func _play_bgm(name: String) -> void:
	var a := _audio()
	if a != null and a.has_method("play_bgm"):
		a.play_bgm(name)


func _play_se(name: String) -> void:
	var a := _audio()
	if a != null and a.has_method("play_se"):
		a.play_se(name)


# ---------------------------------------------------------------- HUD
func _update_hud() -> void:
	_hud.set_values(_hp, max_hp, _gauge, gauge_max, _score,
		_wave, wave_counts.size(), _spawn_left + _enemies.size(), _combo)


# ---------------------------------------------------------------- 敵
func _pick_kind() -> int:
	var r := randf()
	var kp := knight_probs[_wave] if _wave < knight_probs.size() else 0.0
	var hp_ := hunter_probs[_wave] if _wave < hunter_probs.size() else 1.0
	if r < kp:
		return 2
	if r < kp + hp_:
		return 0
	return 1


func _spawn_pos() -> Vector2:
	match randi() % 4:
		0:
			return Vector2(_spawn_left_top.position.x,
				randf_range(_spawn_left_top.position.y, _spawn_left_bottom.position.y))
		1:
			return Vector2(_spawn_right_top.position.x,
				randf_range(_spawn_right_top.position.y, _spawn_right_bottom.position.y))
		2:
			return Vector2(randf_range(_spawn_top_left.position.x, _spawn_top_right.position.x),
				_spawn_top_left.position.y)
		_:
			return Vector2(randf_range(_spawn_bottom_left.position.x, _spawn_bottom_right.position.x),
				_spawn_bottom_left.position.y)


func _spawn_enemy(kind: int = -1, pos: Vector2 = Vector2.INF) -> void:
	if kind < 0:
		kind = _pick_kind()
	var scene: PackedScene = [HUNTER_SCENE, GHOST_SCENE, KNIGHT_SCENE][kind]
	var enemy: Node2D = scene.instantiate()
	_enemies_root.add_child(enemy)
	var p := pos if pos != Vector2.INF else _spawn_pos()
	enemy.setup(p, randf_range(1.0 - enemy_speed_variation, 1.0 + enemy_speed_variation),
		randf_range(enemy_first_attack_min, enemy_first_attack_max))
	_enemies.append(enemy)
	_spawn_spark(p, 0.9, Color(0.6, 0.3, 0.8))
	if pos == Vector2.INF:
		_spawn_left -= 1


func _kill_enemy(enemy: Node2D) -> void:
	_score += kill_score
	_spawn_spark(enemy.arena_pos + Vector2(0, -50), 1.5, Color(0.9, 0.25, 0.3))
	var drops := knight_drops if enemy.kind == 2 else (1 if randf() < drop_chance else 0)
	for i in drops:
		_spawn_shard(enemy.arena_pos + Vector2(randf_range(-16, 16), randf_range(-8, 8)))
	_enemies.erase(enemy)
	enemy.queue_free()
	_update_hud()


func _spawn_shard(pos: Vector2) -> void:
	var shard: Node2D = SHARD_SCENE.instantiate()
	_shards_root.add_child(shard)
	shard.setup(pos)
	_shards.append(shard)


func _spawn_spark(pos: Vector2, big: float, col: Color) -> void:
	var s: Node2D = SPARK_SCENE.instantiate()
	s.position = pos
	s.big = big
	s.col = col
	_fx_root.add_child(s)
	_sparks.append({"node": s, "t": spark_duration})


func _spawn_bat(pos: Vector2, vel: Vector2, life: float) -> void:
	var b: Node2D = BAT_SCENE.instantiate()
	b.position = pos
	_fx_root.add_child(b)
	_bats.append({"node": b, "t": life, "vel": vel})


# ---------------------------------------------------------------- 戦闘API
func try_attack() -> void:
	if _finished or _atk_cd > 0.0:
		return
	_atk_cd = attack_cooldown
	_atk_anim = 1.0
	_play_se("vampire_slash")
	var slash: Node2D = SLASH_SCENE.instantiate()
	slash.position = _player_pos
	slash.scale.x = float(_facing)
	_fx_root.add_child(slash)
	_slashes.append({"node": slash, "t": slash_duration})
	var hit_any := false
	for enemy in _enemies.duplicate():
		var d: Vector2 = enemy.arena_pos - _player_pos
		d.y *= attack_y_scale # 縦は少し狭く
		if d.length() <= attack_range + enemy.radius and d.x * float(_facing) >= -attack_back:
			hit_any = true
			_combo += 1
			_combo_t = combo_window
			enemy.hp -= attack_damage
			enemy.flash = 1.0
			enemy.kb = Vector2(float(_facing) * knockback_x, d.y * knockback_y_factor)
			_spawn_spark(enemy.arena_pos + Vector2(0, -50), 0.9, Color(1, 0.8, 0.5))
			if enemy.hp <= 0:
				_kill_enemy(enemy)
	if hit_any:
		_score += hit_score
		_play_se("vampire_hit")
	_update_hud()


func _input_dir() -> Vector2:
	var dir := _joy_vec
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		dir.y += 1.0
	return dir


func try_dash() -> void:
	if _finished or _dash_cd > 0.0:
		return
	var dir := _input_dir()
	if dir == Vector2.ZERO:
		dir = Vector2(float(_facing), 0)
	_dash_dir = dir.normalized()
	_dash_t = dash_time
	_dash_cd = dash_cooldown
	_invuln_t = maxf(_invuln_t, dash_invuln)
	for i in 3:
		_spawn_bat(_player_pos + Vector2(randf_range(-24, 24), randf_range(-80, -10)),
			Vector2(randf_range(-70, 70), randf_range(-60, -10)), 0.7)


func use_special() -> void:
	if _finished or _gauge < gauge_max:
		return
	_gauge = 0.0
	_play_se("vampire_burst")
	_hud.show_banner("必殺！ 紅月バースト")
	_hud.flash_screen(Color(0.75, 0.1, 0.15, 0.55))
	for i in 10:
		_spawn_bat(_player_pos + Vector2(randf_range(-60, 60), randf_range(-110, -20)),
			Vector2(randf_range(-260, 260), randf_range(-90, 30)), randf_range(0.9, 1.5))
	for enemy in _enemies.duplicate():
		enemy.hp -= special_damage
		enemy.flash = 1.0
		_spawn_spark(enemy.arena_pos + Vector2(0, -50), 1.3, Color(1, 0.3, 0.35))
		if enemy.hp <= 0:
			_kill_enemy(enemy)
	_update_hud()


func _damage_player(dmg: int) -> void:
	if _finished:
		return
	_hp -= dmg
	_play_se("vampire_hurt")
	_hud.flash_screen(Color(1, 0.12, 0.15, 0.4))
	_invuln_t = maxf(_invuln_t, hurt_invuln)
	_update_hud()
	if _hp <= 0:
		_hp = 0
		_finish(false)


func _finish(clear: bool) -> void:
	if _finished:
		return
	_finished = true
	if clear:
		_score += clear_bonus
	_update_hud()
	game_finished.emit(clear, _score)


# ---------------------------------------------------------------- 入力
## 最後に使った入力デバイスでモードを切り替える（タッチ後もマウス攻撃が効く）。
func _set_touch_mode(touch: bool) -> void:
	if _touch_mode != touch:
		_touch_mode = touch
		_hud.set_help(_touch_mode)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		var vp := get_viewport().get_visible_rect().size
		if st.pressed:
			_last_touch_msec = Time.get_ticks_msec()
			_set_touch_mode(true)
			# 左側エリアのみスティック（右側ボタンと干渉させない）
			if st.position.x < vp.x * 0.45 and st.position.y > vp.y * 0.3 and _joy_index < 0:
				_joy_index = st.index
				_joy_origin = st.position
				_joy_vec = Vector2.ZERO
		elif st.index == _joy_index:
			_joy_index = -1
			_joy_vec = Vector2.ZERO
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _joy_index:
			# relative は使わず、スティック原点と指の現在位置の差でベクトルを作る
			var d: Vector2 = sd.position - _joy_origin
			if d.length() > 120.0:
				d = d.normalized() * 120.0
			_joy_vec = d / 55.0
			if _joy_vec.length() > 1.0:
				_joy_vec = _joy_vec.normalized()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			# タッチからエミュレートされたマウスは無視（直後の本物クリックは効く）
			if Time.get_ticks_msec() - _last_touch_msec < 80:
				return
			_set_touch_mode(false)
			try_attack()
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			_set_touch_mode(false)
			match k.keycode:
				KEY_J:
					try_attack()
				KEY_K, KEY_SHIFT:
					try_dash()
				KEY_L:
					use_special()


# ---------------------------------------------------------------- 毎フレーム
func _process(delta: float) -> void:
	_time += delta
	_background.set_time(_time)
	_atk_cd = maxf(0.0, _atk_cd - delta)
	_atk_anim = maxf(0.0, _atk_anim - delta * 4.5)
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_invuln_t = maxf(0.0, _invuln_t - delta)
	if _combo_t > 0.0:
		_combo_t -= delta
		if _combo_t <= 0.0:
			_combo = 0
			_update_hud()
	_hud.set_joy(_joy_index >= 0, _joy_origin, _joy_origin + _joy_vec * 46.0)
	_heroine.set_visual(_time, _heroine.walk, _atk_anim)
	_heroine.position = _player_pos
	_heroine.scale.x = float(_facing)
	_heroine.modulate.a = 0.4 if (_invuln_t > 0.0 and _dash_t <= 0.0 and int(_time * 12.0) % 2 == 0) else 1.0
	if _finished:
		return

	var move := _input_dir()
	if move.length() > 1.0:
		move = move.normalized()
	if _dash_t > 0.0:
		_dash_t -= delta
		_player_pos += _dash_dir * dash_speed * delta
		_walk_phase += delta * 2.0
	else:
		_player_pos += move * move_speed * delta
		if move != Vector2.ZERO:
			_walk_phase += delta * 2.6
			if absf(move.x) > 0.15:
				_facing = 1 if move.x > 0.0 else -1
	_heroine.walk = _walk_phase if move != Vector2.ZERO or _dash_t > 0.0 else 0.0
	_player_pos.x = clampf(_player_pos.x, arena.position.x + player_clamp_left, arena.end.x - player_clamp_right)
	_player_pos.y = clampf(_player_pos.y, arena.position.y + player_clamp_top, arena.end.y - player_clamp_bottom)
	_heroine.position = _player_pos
	if _btn_attack:
		try_attack()

	_update_waves(delta)
	_update_enemies(delta)
	_update_shards(delta)
	_update_fx(delta)
	_update_hud()


func _update_waves(delta: float) -> void:
	if _wave < 0:
		_between_t -= delta
		if _between_t <= 0.0:
			_start_wave(0)
		return
	if _wave_clear_wait:
		_between_t -= delta
		if _between_t <= 0.0:
			_wave_clear_wait = false
			_start_wave(_wave + 1)
		return
	if _spawn_left > 0:
		_spawn_t -= delta
		if _spawn_t <= 0.0 and _enemies.size() < max_concurrent_enemies:
			_spawn_t = wave_intervals[_wave]
			_spawn_enemy()
			_update_hud()
	elif _enemies.is_empty():
		if _wave >= wave_counts.size() - 1:
			_finish(true)
			return
		# クリアバナーを見せてから次ウェーブへ（旧: 即上書きで見えなかった）
		_score += wave_clear_bonus
		_hud.show_banner("WAVE %d クリア！ ボーナス+%d" % [_wave + 1, wave_clear_bonus],
			wave_clear_banner_time)
		_wave_clear_wait = true
		_between_t = wave_clear_banner_time
		_update_hud()


func _start_wave(idx: int) -> void:
	_wave = idx
	_spawn_left = wave_counts[idx]
	_spawn_t = first_spawn_delay
	_hud.show_banner("WAVE %d" % (idx + 1) if idx < wave_counts.size() - 1 else "最終WAVE！")
	_update_hud()


func _update_enemies(delta: float) -> void:
	for enemy in _enemies:
		var p: Vector2 = enemy.arena_pos
		var to := _player_pos - p
		to.y *= approach_y_scale
		var dist := to.length()
		if enemy.kb.length() > 4.0:
			p += enemy.kb * delta
			enemy.kb = enemy.kb * maxf(0.0, 1.0 - delta * 7.0)
		elif dist > enemy.radius + approach_extra:
			p += to.normalized() * enemy.speed * delta
		else:
			enemy.atk_cd -= delta
			if enemy.atk_cd <= 0.0:
				enemy.atk_cd = enemy_attack_interval
				if _invuln_t <= 0.0:
					_damage_player(enemy.dmg)
				_spawn_spark(_player_pos + Vector2(0, -50), 0.7, Color(1, 0.5, 0.3))
		enemy.arena_pos = p
	# 敵同士の重なり回避（軽い分離）
	for i in _enemies.size():
		for j in range(i + 1, _enemies.size()):
			var a: Vector2 = _enemies[i].arena_pos
			var b: Vector2 = _enemies[j].arena_pos
			var d := b - a
			var min_d: float = _enemies[i].radius + _enemies[j].radius - separation_slack
			if d.length() > 0.01 and d.length() < min_d:
				var push := d.normalized() * (min_d - d.length()) * separation_push
				_enemies[i].arena_pos = a - push
				_enemies[j].arena_pos = b + push
	for enemy in _enemies:
		var p: Vector2 = enemy.arena_pos
		p.x = clampf(p.x, arena.position.x + enemy_clamp_x, arena.end.x - enemy_clamp_x)
		p.y = clampf(p.y, arena.position.y + enemy_clamp_top, arena.end.y - enemy_clamp_bottom)
		enemy.arena_pos = p
		enemy.flash = maxf(0.0, enemy.flash - delta * enemy_flash_decay)
		enemy.position = p - Vector2(0, ghost_hover_offset) if enemy.kind == 1 else p
		enemy.set_visual(_time)


func _update_shards(delta: float) -> void:
	for shard in _shards.duplicate():
		var p: Vector2 = shard.arena_pos
		var d := _player_pos + Vector2(0, -46) - p
		if d.length() < shard_magnet_range:
			p += d.normalized() * shard_magnet_speed * delta
			shard.arena_pos = p
		shard.position = p
		shard.set_time(_time)
		if d.length() < shard_pickup_range:
			_hp = mini(max_hp, _hp + shard_heal)
			_gauge = minf(gauge_max, _gauge + shard_gauge_gain)
			_score += shard_score
			_play_se("vampire_blood")
			_spawn_spark(p, 0.7, Color(1, 0.35, 0.4))
			_shards.erase(shard)
			shard.queue_free()
			_update_hud()


func _update_fx(delta: float) -> void:
	for s in _sparks.duplicate():
		s["t"] = float(s["t"]) - delta
		var n: Node2D = s["node"]
		n.life = clampf(float(s["t"]) / spark_duration, 0.0, 1.0)
		n.queue_redraw()
		if float(s["t"]) <= 0.0:
			n.queue_free()
			_sparks.erase(s)
	for s in _slashes.duplicate():
		s["t"] = float(s["t"]) - delta
		var n: Node2D = s["node"]
		n.life = clampf(float(s["t"]) / slash_duration, 0.0, 1.0)
		n.queue_redraw()
		if float(s["t"]) <= 0.0:
			n.queue_free()
			_slashes.erase(s)
	for b in _bats.duplicate():
		b["t"] = float(b["t"]) - delta
		var n: Node2D = b["node"]
		n.position += (b["vel"] as Vector2) * delta
		n.t = _time
		n.queue_redraw()
		if float(b["t"]) <= 0.0:
			n.queue_free()
			_bats.erase(b)
