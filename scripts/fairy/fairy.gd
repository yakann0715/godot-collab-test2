extends Area2D
## 妖精（プレイヤー）。ルート位置＝判定中心。見た目（Visual）だけ上下に揺れ、
## バリアは揺れずに中心へ追従する（旧挙動どおり）。
## 当たり判定半径は CollisionShape2D の円半径が正（旧値30）。
## 実素材スロット image_path があれば Sprite2D 表示に差し替える。

@export var image_path := "res://assets/images/fairy_heroine.png"
@export var bob_amplitude := 3.0
@export var bob_speed := 2.4
@export var blink_alpha := 0.35

@onready var _visual: Node2D = $Visual
@onready var _art: Node2D = $Visual/Art
@onready var _sprite: Sprite2D = $Visual/Sprite2D
@onready var _barrier: Node2D = $Barrier
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_apply_image_slot()


func _apply_image_slot() -> void:
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null:
			_sprite.texture = tex
			_sprite.visible = true
			_art.visible = false


func hit_radius() -> float:
	var circle := _shape.shape as CircleShape2D
	return circle.radius if circle != null else 30.0


## 毎フレーム、ゲーム本体から時刻と無敵点滅の有無を受け取る。
func update_visual(time: float, blinking: bool) -> void:
	_visual.position.y = sin(time * bob_speed) * bob_amplitude
	_visual.modulate.a = blink_alpha if blinking else 1.0
	_art.set("time", time)
	_art.queue_redraw()


func set_barrier_active(active: bool, time: float) -> void:
	_barrier.visible = active
	if active:
		_barrier.set("time", time)
		_barrier.queue_redraw()
