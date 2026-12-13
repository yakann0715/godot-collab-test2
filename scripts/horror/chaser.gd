extends CharacterBody3D
## 追跡者。見た目・当たり判定は chaser.tscn の子ノード（ダミー）。
## assets/models/chaser.glb が置かれれば実モデルに差し替わる（目と赤ライトは残る）。

signal caught

@export var model_path := "res://assets/models/chaser.glb"
@export var model_scale := 0.7
@export var speed := 3.0
@export var speed_after_key := 3.6
@export var repath_interval := 0.4
@export var waypoint_reach := 0.45
@export var catch_distance := 1.25
@export var gravity := 12.0
@export var sway_amplitude := 0.045
@export var lamp_energy_base := 1.0
@export var lamp_pulse := 0.25
@export var camera_shake_range := 7.0
@export var camera_shake_max := 0.04

var active := false

var _world: Node
var _target: Node3D
var _astar: AStarGrid2D
var _path: Array[Vector2i] = []
var _repath := 0.0
var _caught_sent := false
var _t := 0.0
var _model: Node3D

@onready var _dummy: Node3D = $Dummy
@onready var _body: MeshInstance3D = $Dummy/Body
@onready var _lamp: OmniLight3D = $Lamp
@onready var _model_slot: Node3D = $ModelSlot


func setup(world: Node, astar: AStarGrid2D, target: Node3D) -> void:
	_world = world
	_astar = astar
	_target = target


func _ready() -> void:
	floor_snap_length = 0.3
	if ResourceLoader.exists(model_path):
		_model = (load(model_path) as PackedScene).instantiate()
		_model.scale = Vector3.ONE * model_scale
		_model.rotation.y = PI
		_model_slot.add_child(_model)
		_dummy.visible = false


func _physics_process(delta: float) -> void:
	if not active or _target == null or _world == null:
		return
	_t += delta
	_body.rotation.z = sin(_t * 2.3) * sway_amplitude
	_lamp.light_energy = lamp_energy_base + sin(_t * 7.0) * lamp_pulse
	_repath -= delta
	if _repath <= 0.0:
		_repath = repath_interval
		_recompute_path()
	var goal := _target.global_position
	if not _path.is_empty():
		var wp: Vector3 = _world.cell_to_world(_path[0].x, _path[0].y)
		wp.y = global_position.y
		if Vector2(wp.x - global_position.x, wp.z - global_position.z).length() < waypoint_reach:
			_path.pop_front()
		else:
			goal = wp
	var to_goal := Vector2(goal.x - global_position.x, goal.z - global_position.z)
	var dir := Vector3.ZERO
	if to_goal.length() > 0.05:
		dir = Vector3(to_goal.x, 0, to_goal.y).normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= gravity * delta
	move_and_slide()
	if Vector2(velocity.x, velocity.z).length() > 0.2:
		var look := global_position + Vector3(velocity.x, 0, velocity.z)
		look_at(Vector3(look.x, global_position.y, look.z), Vector3.UP)
	var dist := Vector2(_target.global_position.x - global_position.x,
		_target.global_position.z - global_position.z).length()
	if dist < catch_distance and not _caught_sent:
		_caught_sent = true
		active = false
		caught.emit()


func _process(delta: float) -> void:
	# 旧作は _t を物理と描画の両方で進めていた（約2倍速）。不具合として修正し、ここでは進めない。
	if _model != null:
		var breath := 1.0 + sin(_t * 1.6) * 0.02
		_model.scale = Vector3.ONE * model_scale * breath
		if velocity.length() > 0.1:
			_model.rotation.z = sin(_t * 5.0) * 0.03
			_model.position.y = absf(sin(_t * 5.0)) * 0.04
		else:
			_model.rotation.z = 0.0
			_model.position.y = 0.0
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var dist := global_position.distance_to(cam.global_position)
		var prox := clampf((camera_shake_range - dist) / camera_shake_range, 0.0, 1.0)
		cam.h_offset = randf_range(-1.0, 1.0) * camera_shake_max * prox * prox
		cam.v_offset = randf_range(-1.0, 1.0) * camera_shake_max * prox * prox


func _recompute_path() -> void:
	var from_cell: Vector2i = _world.world_to_cell(global_position)
	var to_cell: Vector2i = _world.world_to_cell(_target.global_position)
	var ids := _astar.get_id_path(from_cell, to_cell)
	_path.clear()
	for i in range(1, ids.size()):
		_path.append(Vector2i(roundi(ids[i].x), roundi(ids[i].y)))
