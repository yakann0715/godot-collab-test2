extends CharacterBody3D
## 一人称プレイヤー。見た目・ライト・当たり判定は player.tscn の子ノード。
## 数値は @export（初期値は旧作と同じ）。

@export var walk_speed := 4.3
@export var sprint_speed := 6.8
@export var gravity := 12.0
@export var mouse_sensitivity := 0.0022
@export_range(0.0, 1.6) var pitch_limit := 1.35
@export var stamina_drain := 0.22
@export var stamina_regen := 0.16
@export var stamina_unlock := 0.25
@export var auto_sprint_stick := 0.92
@export var flashlight_energy := 3.2
@export var flashlight_range := 20.0
@export var flashlight_angle := 30.0
@export var boost_energy := 5.0
@export var boost_range := 28.0
@export var boost_angle := 34.0
@export var flicker_chance := 0.18
@export var bob_amplitude_y := 0.028
@export var bob_amplitude_x := 0.014

var external_move := Vector2.ZERO
var external_sprint := false
var look_scale := 1.0
var flicker_target := false

var _pitch := 0.0
var _stamina := 1.0
var _stamina_lock := false
var _bob_t := 0.0
var _light_on := true
var _boost_t := 0.0

@onready var _head: Node3D = $Head
@onready var _camera: Camera3D = $Head/Camera3D
@onready var _spot: SpotLight3D = $Head/Camera3D/Flashlight


func _ready() -> void:
	floor_snap_length = 0.5  # 階段の下りでも床から離れないように


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		apply_look(event.relative, mouse_sensitivity)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_F:
			toggle_flashlight()
		if event.physical_keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(delta: float) -> void:
	if _boost_t > 0.0:
		_boost_t = maxf(_boost_t - delta, 0.0)
		if _boost_t <= 0.0:
			_spot.spot_range = flashlight_range
			_spot.spot_angle = flashlight_angle
	var base_energy := boost_energy if _boost_t > 0.0 else flashlight_energy
	if _light_on and flicker_target and randf() < flicker_chance:
		_spot.light_energy = randf_range(0.3, base_energy)
	elif _light_on:
		_spot.light_energy = lerpf(_spot.light_energy, base_energy, delta * 18.0)


func _physics_process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input_dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input_dir.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		input_dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		input_dir.x += 1.0
	input_dir += external_move
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	var want_sprint := Input.is_physical_key_pressed(KEY_SHIFT) or external_sprint \
		or external_move.length() > auto_sprint_stick
	var moving := input_dir.length() > 0.05
	if want_sprint and moving and not _stamina_lock:
		_stamina = maxf(_stamina - delta * stamina_drain, 0.0)
		if _stamina <= 0.0:
			_stamina_lock = true
	else:
		_stamina = minf(_stamina + delta * stamina_regen, 1.0)
		if _stamina > stamina_unlock:
			_stamina_lock = false
	var speed := walk_speed
	if want_sprint and moving and not _stamina_lock:
		speed = sprint_speed
	var direction := transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	direction.y = 0.0
	direction = direction.normalized() if direction.length() > 0.001 else Vector3.ZERO
	velocity.x = direction.x * speed * minf(input_dir.length(), 1.0)
	velocity.z = direction.z * speed * minf(input_dir.length(), 1.0)
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= gravity * delta
	move_and_slide()
	var h_speed := Vector2(velocity.x, velocity.z).length()
	if h_speed > 0.3 and is_on_floor():
		_bob_t += delta * h_speed * 1.7
		_camera.position.y = sin(_bob_t * 2.0) * bob_amplitude_y
		_camera.position.x = cos(_bob_t) * bob_amplitude_x
	else:
		_camera.position = _camera.position.lerp(Vector3.ZERO, delta * 6.0)


func apply_look(relative: Vector2, sensitivity: float) -> void:
	var s := sensitivity * look_scale
	rotate_y(-relative.x * s)
	_pitch = clampf(_pitch - relative.y * s, -pitch_limit, pitch_limit)
	_head.rotation.x = _pitch


func toggle_flashlight() -> void:
	_light_on = not _light_on
	_spot.visible = _light_on


func is_light_on() -> bool:
	return _light_on


func get_stamina() -> float:
	return _stamina


## 乾電池使用: 一定時間だけ懐中電灯を明るく遠くまで届くようにする（重ね使用は時間リセット）。
func apply_flashlight_boost(duration: float) -> void:
	_boost_t = duration
	_spot.spot_range = boost_range
	_spot.spot_angle = boost_angle
	if not _light_on:
		toggle_flashlight()


func get_boost_remaining() -> float:
	return _boost_t


## スタミナドリンク使用: 全回復＋ロック解除。
func restore_stamina() -> void:
	_stamina = 1.0
	_stamina_lock = false
