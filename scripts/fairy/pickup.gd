extends Area2D
## 収集アイテム1個（星屑/花で独立シーン）。
## 取得判定は妖精半径＋この CollisionShape2D 半径（旧値 30+16=46px）。

@export var is_flower := false
@export var drift_amplitude := 12.0 ## 上下に漂う速さ（旧挙動: 少しずつ範囲外へ出ることもある）
@export var drift_frequency := 3.0

var phase := 0.0

@onready var _art: Node2D = $Art
@onready var _shape: CollisionShape2D = $CollisionShape2D


func hit_radius() -> float:
	var circle := _shape.shape as CircleShape2D
	return circle.radius if circle != null else 16.0


func setup(spawn_position: Vector2, spawn_phase: float) -> void:
	position = spawn_position
	phase = spawn_phase


func step(delta: float, scroll_px: float, time: float) -> void:
	var p := position
	p.x -= scroll_px * delta
	p.y += sin(time * drift_frequency + phase) * drift_amplitude * delta
	position = p
	_art.set("time", time)
	_art.queue_redraw()
