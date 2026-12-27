extends CharacterBody3D
## 校内の生徒（敵ではない）。見た目は student.tscn の子ノード（ダミー）。
## assets/models/student.glb が置かれたら実モデルに差し替わる（SLOTS.md 参照）。
## 台詞はインスタンス側の @export dialogue で編集できる（horror_world.tscn）。

@export_multiline var dialogue := "……。"
@export var patrol_a := Vector3.ZERO  # 巡回する廊下の端A（ワールド座標）
@export var patrol_b := Vector3.ZERO  # 巡回する廊下の端B。A==B ならその場に立つ
@export var walk_speed := 1.1
@export var wait_at_ends := 2.5  # 端で立ち止まる秒数
@export var talk_distance := 2.3
@export var model_path := "res://assets/models/student.glb"
@export var model_scale := 1.0
@export var uniform_color := Color(0.08, 0.10, 0.22):
	set(value):
		uniform_color = value
		_apply_uniform()

var _target := Vector3.ZERO
var _wait_t := 0.0
var _talk_t := 0.0
var _t := 0.0
var _moving := false
var _model: Node3D

@onready var _dummy: Node3D = $Dummy
@onready var _model_slot: Node3D = $ModelSlot


func _ready() -> void:
	floor_snap_length = 0.5
	_target = patrol_b
	_apply_uniform()
	if ResourceLoader.exists(model_path):
		_model = (load(model_path) as PackedScene).instantiate() as Node3D
		_model.scale = Vector3.ONE * model_scale
		_model_slot.add_child(_model)
		_dummy.visible = false


func _apply_uniform() -> void:
	var torso := get_node_or_null("Dummy/Torso") as MeshInstance3D
	if torso == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = uniform_color
	mat.roughness = 0.9
	torso.material_override = mat
	var skirt := get_node_or_null("Dummy/Skirt") as MeshInstance3D
	if skirt != null:
		skirt.material_override = mat


## 話しかけられたら、その場で止まって主人公の方を向く。
func talk(from_pos: Vector3) -> void:
	_talk_t = 4.0
	var look := Vector3(from_pos.x, global_position.y, from_pos.z)
	if look.distance_squared_to(global_position) > 0.01:
		look_at(look, Vector3.UP)


func is_talking() -> bool:
	return _talk_t > 0.0


func _physics_process(delta: float) -> void:
	_t += delta
	_talk_t = maxf(_talk_t - delta, 0.0)
	_moving = false
	var dir := Vector3.ZERO
	if _talk_t <= 0.0 and patrol_a != patrol_b:
		if _wait_t > 0.0:
			_wait_t -= delta
		else:
			var to := Vector2(_target.x - global_position.x, _target.z - global_position.z)
			if to.length() < 0.4:
				_wait_t = wait_at_ends
				_target = patrol_a if _target == patrol_b else patrol_b
			else:
				dir = Vector3(to.x, 0.0, to.y).normalized()
				_moving = true
	velocity.x = dir.x * walk_speed
	velocity.z = dir.z * walk_speed
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= 12.0 * delta
	move_and_slide()
	if _moving:
		var look := global_position + dir
		look_at(Vector3(look.x, global_position.y, look.z), Vector3.UP)
	# 歩行の上下動／立ち止まりの微かな揺れ（ダミー・実モデル共通）
	var bob := absf(sin(_t * 6.0)) * 0.035 if _moving else sin(_t * 1.4) * 0.006
	_dummy.position.y = bob
	if _model != null:
		_model.position.y = bob
