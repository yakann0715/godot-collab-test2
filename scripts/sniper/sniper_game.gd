extends Node2D
## ミニゲーム『背面射撃 スナイパー作戦』（2D）。
## 普段はガンナーを背後から見る背面視点。照準で一人称の照準視点に切り替わる
## （2Dワールドをズームし、ガンナーを隠してスコープ枠とクロスヘア、
## ライフルの描画を重ねる）。敵ロボットが3レーンを進んでくるので、
## 位置を変えて避けつつ狙撃して全5ウェーブを守り切る。
## 操作: A/D・◀▶ボタン=移動 / 右クリック・Space・照準ボタン=照準切替 /
## クリック・射撃ボタン=射撃 / R・装填ボタン=リロード。
## 終了したら game_finished を emit する（メニュー/結末画面は親が持つ）。

signal game_finished(clear: bool, score: int)

const ENEMY_SCENE: PackedScene = preload("res://scenes/sniper/enemy.tscn")
const ENEMY_SHOT_SCENE: PackedScene = preload("res://scenes/sniper/enemy_shot.tscn")
const SPARK_SCENE: PackedScene = preload("res://scenes/sniper/spark.tscn")

@export_group("プレイヤー")
@export var max_hp := 100
@export var move_speed := 380.0
@export var move_range := 300.0 ## 中央からの移動範囲（±px）
@export var mag_size := 5
@export var reload_time := 1.4
@export var fire_cooldown_normal := 0.3
@export var fire_cooldown_aim := 0.55
@export var damage_normal := 1
@export var damage_aim := 2
@export var button_spread := Vector2(70, 45) ## 射撃ボタン時のばらつき
@export var mouse_spread := Vector2(26, 18) ## クリック射撃時のばらつき
@export var normal_fire_target_y := 330.0
@export var normal_fire_x_factor := 0.45 ## 通常射撃の狙点Xへの移動オフセット反映率
@export var muzzle_flash_time := 0.07
@export var recoil_decay_rate := 6.0

@export_group("照準・カメラ")
@export var view_center := Vector2(640, 360)
@export var aim_zoom := 1.9
@export var aim_camera_range := Vector2(230, 105) ## 照準時のカメラ移動範囲
@export var aim_camera_y_offset := -25.0
@export_range(0.0, 1.0) var crosshair_range_factor := 0.38 ## 画面中心からのクロスヘア移動率
@export var aim_mouse_factor := 1.25
@export var aim_drag_sensitivity := 0.0035
@export var aim_drag_clamp_px := 80.0
@export var zoom_lerp_rate := 8.0
@export var camera_lerp_rate := 10.0

@export_group("ウェーブ")
@export var wave_counts := PackedInt32Array([4, 6, 7, 9, 11])
@export var wave_hp := PackedInt32Array([2, 2, 3, 3, 4])
@export var wave_speed := PackedFloat32Array([1.7, 2.0, 2.3, 2.7, 3.1])
@export var wave_shoot_interval := PackedFloat32Array([3.0, 2.7, 2.4, 2.1, 1.8])
@export var start_delay := 1.2 ## 開始からWAVE1までの待ち
@export var first_spawn_delay := 0.4 ## ウェーブ開始から最初の敵まで
@export var spawn_interval := 1.5
@export var wave_clear_delay := 1.6 ## クリアバナー表示から次ウェーブ開始まで
@export var kill_score := 100
@export var wave_clear_bonus := 250
@export var final_clear_bonus := 500

@export_group("敵")
@export_range(0.0, 1.0) var enemy_depth_stop := 0.78 ## 停止して射撃を始める奥行き
@export var enemy_depth_rate := 0.028 ## 奥行き進行 = 速度係数 × これ / 秒
@export_range(0.0, 0.5) var enemy_speed_variation := 0.1 ## 速度の個体差 ±10%
@export var enemy_far_y := 330.0
@export var enemy_near_y := 552.0
@export var enemy_y_curve := 1.25
@export var enemy_lane_converge_min := 0.3 ## 最奥でのレーン横ずれの縮小率
@export var enemy_scale_min := 0.38
@export var enemy_scale_max := 1.12
@export var enemy_muzzle_y := -80.0 ## 敵弾の発射位置（拡大率を掛ける）

@export_group("敵弾")
@export var enemy_shot_speed := 460.0
@export var enemy_shot_damage := 9
@export var enemy_shot_hit_dx := 95.0 ## 着弾点とガンナーの横差がこれ未満で被弾
@export var enemy_shot_target_y_offset := -60.0

@export_group("演出")
@export var spark_big_kill := 1.7
@export var spark_big_hit := 0.8
@export var spark_big_miss := 0.6
@export var gunner_bob_amplitude := 2.0
@export var gunner_bob_speed := 2.2
@export var gunner_sway_speed := 1.6

enum Phase { START_WAIT, FIGHTING, WAVE_CLEAR_WAIT, FINISHED }

var _phase := Phase.START_WAIT
var _time := 0.0
var _hp := 0
var _score := 0
var _ammo := 0
var _reloading := false
var _reload_t := 0.0
var _fire_cd := 0.0
var _recoil := 0.0
var _muzzle_flash_t := 0.0
var _gunner_off := 0.0
var _aiming := false
var _aim := Vector2.ZERO ## -1..1 の照準オフセット
var _zoom := 1.0
var _btn_left := false
var _btn_right := false
var _wave := -1
var _spawn_left := 0
var _spawn_t := 0.0
var _between_t := 0.0
var _pending_wave := 0
var _enemies: Array = []
var _shots: Array = []
var _sparks: Array = []
var _lane_offsets: Array[float] = []
var _gunner_home := Vector2(640, 662)
var _cover_home := Vector2(640, 668)
var _touch_input := false ## 最後に使った入力がタッチか（照準追従の切替用）
var _help_touch := false
var _audio: Node

@onready var _background = $Background
@onready var _enemies_root: Node2D = $Enemies
@onready var _shots_root: Node2D = $Shots
@onready var _sparks_root: Node2D = $Sparks
@onready var _cover: Node2D = $Cover
@onready var _gunner = $Gunner
@onready var _camera: Camera2D = $Camera2D
@onready var _hud = $Hud


func _ready() -> void:
	_hp = max_hp
	_ammo = mag_size
	_between_t = start_delay
	# レーン位置と定位置はシーン内の Marker2D から読む
	for marker_name in ["LaneLeft", "LaneCenter", "LaneRight"]:
		var marker := get_node_or_null("Markers/" + marker_name) as Marker2D
		if marker != null:
			_lane_offsets.append(marker.position.x - view_center.x)
	if _lane_offsets.is_empty():
		_lane_offsets = [-300.0, 0.0, 300.0]
	var gunner_marker := get_node_or_null("Markers/GunnerHome") as Marker2D
	if gunner_marker != null:
		_gunner_home = gunner_marker.position
	var cover_marker := get_node_or_null("Markers/CoverHome") as Marker2D
	if cover_marker != null:
		_cover_home = cover_marker.position
	_gunner.position = _gunner_home
	_cover.position = _cover_home
	_camera.position = view_center
	_camera.make_current()
	_hud.move_left_changed.connect(func(p: bool) -> void: _btn_left = p)
	_hud.move_right_changed.connect(func(p: bool) -> void: _btn_right = p)
	_hud.aim_pressed.connect(func() -> void: set_aim(not _aiming))
	_hud.shoot_pressed.connect(fire)
	_hud.reload_pressed.connect(start_reload)
	_help_touch = DisplayServer.is_touchscreen_available()
	_hud.set_help_touch(_help_touch)
	_audio = get_node_or_null("/root/AudioSlots")
	if _audio != null and _audio.has_method("play_bgm"):
		_audio.call("play_bgm", "bgm_sniper")
	_update_hud()


func _play_se(se_name: String) -> void:
	if _audio != null and _audio.has_method("play_se"):
		_audio.call("play_se", se_name)


func _gunner_pos() -> Vector2:
	return Vector2(_gunner_home.x + _gunner_off, _gunner_home.y)


func _update_hud() -> void:
	_hud.set_hp(_hp, max_hp)
	_hud.set_score(_score)
	_hud.set_ammo(_ammo, mag_size)
	_hud.set_wave(_wave, wave_counts.size(), _spawn_left + _enemies.size())
	_hud.set_reloading(_reloading)


# ---------------------------------------------------------------- 公開API
func is_aiming() -> bool:
	return _aiming


func set_aim(on: bool) -> void:
	if _phase == Phase.FINISHED:
		return
	_aiming = on
	_gunner.visible = not on
	_hud.set_aiming(on)
	if not on:
		_aim = Vector2.ZERO


## 現在のクロスヘアが指すワールド座標
func aim_world_point() -> Vector2:
	var vp := get_viewport().get_visible_rect().size
	if vp == Vector2.ZERO:
		vp = view_center * 2.0
	var screen := vp * 0.5 + _aim * vp * crosshair_range_factor
	return get_viewport().get_canvas_transform().affine_inverse() * screen


func start_reload() -> void:
	if _phase == Phase.FINISHED or _reloading or _ammo == mag_size:
		return
	_reloading = true
	_reload_t = reload_time
	_play_se("sniper_reload")
	_update_hud()


## 射撃ボタン用: 照準中はクロスヘアへ、通常は正面へばらつき付きで撃つ。
func fire() -> void:
	if _aiming:
		_fire_at(aim_world_point(), damage_aim)
	else:
		var target := Vector2(view_center.x + _gunner_off * normal_fire_x_factor, normal_fire_target_y)
		target += Vector2(randf_range(-button_spread.x, button_spread.x),
			randf_range(-button_spread.y, button_spread.y))
		_fire_at(target, damage_normal)


# ---------------------------------------------------------------- 射撃・被弾
func _fire_at(point: Vector2, dmg: int) -> void:
	if _phase == Phase.FINISHED or _reloading or _fire_cd > 0.0:
		return
	if _ammo <= 0:
		start_reload()
		return
	_ammo -= 1
	_fire_cd = fire_cooldown_aim if _aiming else fire_cooldown_normal
	_recoil = 1.0
	_muzzle_flash_t = muzzle_flash_time
	_play_se("sniper_shot")
	# 範囲内に入った敵のうち最も手前（depth最大）を優先
	var best = null
	for e in _enemies:
		var center: Vector2 = e.position + e.hit_center_offset()
		var half: Vector2 = e.hit_half_extents()
		if absf(point.x - center.x) <= half.x and absf(point.y - center.y) <= half.y:
			if best == null or e.depth > best.depth:
				best = e
	if best != null:
		_play_se("sniper_hit")
		_spawn_spark(point, spark_big_hit, Color(1, 0.8, 0.3))
		if best.apply_damage(dmg):
			_kill_enemy(best)
	_update_hud()


func _kill_enemy(e) -> void:
	_score += kill_score
	_spawn_spark(e.position + Vector2(0, -90 * e.scale.x), spark_big_kill, Color(1, 0.55, 0.2))
	_enemies.erase(e)
	e.queue_free()
	_update_hud()


func _damage_player(dmg: int) -> void:
	if _phase == Phase.FINISHED:
		return
	_hp = maxi(0, _hp - dmg)
	_hud.damage_flash()
	_play_se("sniper_hurt")
	_update_hud()
	if _hp <= 0:
		_finish(false)


func _finish(clear: bool) -> void:
	if _phase == Phase.FINISHED:
		return
	_phase = Phase.FINISHED
	if clear:
		_score += final_clear_bonus
		_play_se("sniper_wave_clear")
		_update_hud()
	game_finished.emit(clear, _score)


func _spawn_spark(pos: Vector2, big: float, color: Color) -> void:
	var s = SPARK_SCENE.instantiate()
	s.position = pos
	s.setup(big, color)
	_sparks_root.add_child(s)
	_sparks.append(s)


# ---------------------------------------------------------------- 入力
func _set_input_touch(touch: bool) -> void:
	_touch_input = touch
	if _help_touch != touch:
		_help_touch = touch
		_hud.set_help_touch(touch)


var _aim_drag_index := -1 ## 照準ドラッグ中の指番号
var _aim_last := Vector2.ZERO ## 照準の指の前回位置（移動量は位置差分で自前計算する）


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == -2:
			return # タッチからエミュレートされたマウス入力はタッチ側で扱う
		_set_input_touch(false)
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			set_aim(mb.pressed)
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if _hud.is_point_on_button(mb.position):
				return # HUDボタン上のクリックでは撃たない
			if _aiming:
				_fire_at(aim_world_point(), damage_aim)
			else:
				var target := get_global_mouse_position() + Vector2(
					randf_range(-mouse_spread.x, mouse_spread.x),
					randf_range(-mouse_spread.y, mouse_spread.y))
				_fire_at(target, damage_normal)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.device != -2:
			_set_input_touch(false)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		_set_input_touch(true)
		if st.pressed:
			_aim_drag_index = st.index
			_aim_last = st.position
		elif st.index == _aim_drag_index:
			_aim_drag_index = -1
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		_set_input_touch(true)
		if not _aiming:
			return
		if sd.index != _aim_drag_index:
			_aim_drag_index = sd.index
			_aim_last = sd.position
		# 移動量は sd.relative を使わず、指の現在位置と前回位置の差分で出す。
		# Web実機では二本指のとき relative が指同士で混ざって壊れるため
		var d: Vector2 = sd.position - _aim_last
		_aim_last = sd.position
		if d.length() > aim_drag_clamp_px:
			d = d.normalized() * aim_drag_clamp_px
		_aim.x = clampf(_aim.x + d.x * aim_drag_sensitivity, -1.0, 1.0)
		_aim.y = clampf(_aim.y + d.y * aim_drag_sensitivity, -1.0, 1.0)
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			if k.keycode == KEY_SPACE:
				set_aim(not _aiming)
			elif k.keycode == KEY_R:
				start_reload()
			elif k.keycode == KEY_ESCAPE and _aiming:
				set_aim(false)


# ---------------------------------------------------------------- 毎フレーム
func _process(delta: float) -> void:
	_time += delta
	if _fire_cd > 0.0:
		_fire_cd -= delta
	_recoil = maxf(0.0, _recoil - delta * recoil_decay_rate)
	if _muzzle_flash_t > 0.0:
		_muzzle_flash_t -= delta
	_hud.tick_damage_flash(delta)
	if _reloading:
		_reload_t -= delta
		if _reload_t <= 0.0:
			_reloading = false
			_ammo = mag_size
			_update_hud()

	# 背景パララックスとガンナーのアニメーション（終了後も続く）
	_background.set_parallax(_camera.position.x - view_center.x, _time)
	_gunner.visible = not _aiming
	_gunner.position = _gunner_pos()
	_gunner.position.y += sin(_time * gunner_bob_speed) * gunner_bob_amplitude
	var flash_frac := clampf(_muzzle_flash_t / muzzle_flash_time, 0.0, 1.0) if _muzzle_flash_t > 0.0 else 0.0
	_gunner.set_anim(sin(_time * gunner_sway_speed), sin(_time * gunner_bob_speed), _recoil, flash_frac)
	_cover.position = Vector2(_cover_home.x + _gunner_off, _cover_home.y)
	_hud.set_rifle_recoil(_recoil if _aiming else 0.0)

	if _phase == Phase.FINISHED:
		return

	# 移動
	var dir := 0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT) or _btn_left:
		dir -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT) or _btn_right:
		dir += 1
	_gunner_off = clampf(_gunner_off + dir * move_speed * delta, -move_range, move_range)

	# 照準（最後に使ったのがマウスならマウス位置に追従、タッチならドラッグで動く）
	if _aiming and not _touch_input:
		var vp := get_viewport().get_visible_rect().size
		var mp := get_viewport().get_mouse_position()
		if vp.x > 0.0 and vp.y > 0.0:
			_aim.x = clampf(((mp.x / vp.x) * 2.0 - 1.0) * aim_mouse_factor, -1.0, 1.0)
			_aim.y = clampf(((mp.y / vp.y) * 2.0 - 1.0) * aim_mouse_factor, -1.0, 1.0)

	# カメラ（2Dズームで一人称照準を表現）
	var want_pos := view_center
	var want_zoom := 1.0
	if _aiming:
		want_pos = view_center + Vector2(_aim.x * aim_camera_range.x,
			_aim.y * aim_camera_range.y + aim_camera_y_offset)
		want_zoom = aim_zoom
	_zoom = lerpf(_zoom, want_zoom, 1.0 - exp(-zoom_lerp_rate * delta))
	_camera.position = _camera.position.lerp(want_pos, 1.0 - exp(-camera_lerp_rate * delta))
	_camera.zoom = Vector2(_zoom, _zoom)
	# クロスヘアとスコープリングの追従
	var vp2 := get_viewport().get_visible_rect().size
	if vp2 == Vector2.ZERO:
		vp2 = view_center * 2.0
	_hud.set_scope_center(vp2 * 0.5 + _aim * vp2 * crosshair_range_factor, vp2)

	_update_waves(delta)
	_update_enemies(delta)
	_update_shots(delta)
	_update_sparks(delta)


# ---------------------------------------------------------------- ウェーブ
func _update_waves(delta: float) -> void:
	match _phase:
		Phase.START_WAIT, Phase.WAVE_CLEAR_WAIT:
			_between_t -= delta
			if _between_t <= 0.0:
				_start_wave(_pending_wave)
		Phase.FIGHTING:
			if _spawn_left > 0:
				_spawn_t -= delta
				if _spawn_t <= 0.0:
					_spawn_t = spawn_interval
					_spawn_enemy()
					_update_hud()
			elif _enemies.is_empty():
				_on_wave_cleared()


func _start_wave(idx: int) -> void:
	_wave = idx
	_phase = Phase.FIGHTING
	_spawn_left = wave_counts[idx]
	_spawn_t = first_spawn_delay
	_hud.show_banner("WAVE %d スタート！" % (idx + 1))
	_update_hud()


func _on_wave_cleared() -> void:
	if _wave >= wave_counts.size() - 1:
		_finish(true)
		return
	_score += wave_clear_bonus
	_play_se("sniper_wave_clear")
	_hud.show_banner("WAVE %d クリア！ ボーナス+%d" % [_wave + 1, wave_clear_bonus])
	# バナーを読めるよう、少し待ってから次のウェーブを始める
	_pending_wave = _wave + 1
	_between_t = wave_clear_delay
	_phase = Phase.WAVE_CLEAR_WAIT
	_update_hud()


func _spawn_enemy() -> void:
	var e = ENEMY_SCENE.instantiate()
	var speed_factor := wave_speed[_wave] * randf_range(
		1.0 - enemy_speed_variation, 1.0 + enemy_speed_variation)
	e.setup(wave_hp[_wave], speed_factor, wave_shoot_interval[_wave],
		_lane_offsets[randi() % _lane_offsets.size()])
	_enemies_root.add_child(e)
	_place_enemy(e)
	_enemies.append(e)
	_spawn_left -= 1


func _enemy_scale(depth: float) -> float:
	return lerpf(enemy_scale_min, enemy_scale_max, depth)


func _place_enemy(e) -> void:
	var d: float = e.depth
	var x: float = view_center.x + e.lane_offset * lerpf(enemy_lane_converge_min, 1.0, d)
	var y := lerpf(enemy_far_y, enemy_near_y, pow(d, enemy_y_curve))
	e.position = Vector2(x, y)
	var sc := _enemy_scale(d)
	e.scale = Vector2(sc, sc)


func _update_enemies(delta: float) -> void:
	for e in _enemies:
		if e.advance(delta, enemy_depth_stop, enemy_depth_rate):
			_enemy_fire(e)
		_place_enemy(e)
		e.tick_visual(delta, _time)


func _enemy_fire(e) -> void:
	var from: Vector2 = e.position + Vector2(0, enemy_muzzle_y * e.scale.x)
	var target := _gunner_pos() + Vector2(0, enemy_shot_target_y_offset)
	var shot = ENEMY_SHOT_SCENE.instantiate()
	shot.setup(from, target, from.distance_to(target) / enemy_shot_speed)
	_shots_root.add_child(shot)
	_shots.append(shot)


func _update_shots(delta: float) -> void:
	for s in _shots.duplicate():
		if s.advance(delta):
			if absf(s.position.x - _gunner_pos().x) < enemy_shot_hit_dx:
				_damage_player(enemy_shot_damage)
			else:
				_spawn_spark(s.position, spark_big_miss, Color(1, 0.5, 0.2))
			_shots.erase(s)
			s.queue_free()


func _update_sparks(delta: float) -> void:
	for s in _sparks.duplicate():
		if s.advance(delta):
			_sparks.erase(s)
			s.queue_free()
