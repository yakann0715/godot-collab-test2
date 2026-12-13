extends Area2D
## 敵1体。種類ごとに独立シーン（enemy_crow.tscn 等）で、速度・揺れ・追尾と
## 画像スロットは各 .tscn の @export / CollisionShape2D に保存される。
## 当たり判定半径は CollisionShape2D の円半径が正。

@export var extra_speed := 90.0 ## スクロール速度に上乗せする左向き速度 px/秒
@export var sine_amplitude := 0.0 ## 上下の揺れ幅 px（0=直進）
@export var sine_frequency := 0.0 ## 上下の揺れの速さ
@export var chase_speed := 0.0 ## 妖精のYへ寄る速度 px/秒（嵐雲のみ30）
@export var image_path := "res://assets/images/fairy_enemy_crow.png"

var base_y := 0.0
var phase := 0.0

@onready var _art: Node2D = $Visual/Art
@onready var _sprite: Sprite2D = $Visual/Sprite2D
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null:
			_sprite.texture = tex
			_sprite.visible = true
			_art.visible = false


func hit_radius() -> float:
	var circle := _shape.shape as CircleShape2D
	return circle.radius if circle != null else 30.0


func setup(spawn_position: Vector2, spawn_phase: float) -> void:
	position = spawn_position
	base_y = spawn_position.y
	phase = spawn_phase
	_art.set("phase", phase)


## 1フレーム分の移動。scroll_px は現在のスクロール速度 px/秒。
func step(delta: float, scroll_px: float, time: float, fairy_y: float) -> void:
	var p := position
	p.x -= (scroll_px + extra_speed) * delta
	if chase_speed > 0.0:
		base_y = move_toward(base_y, fairy_y, chase_speed * delta)
		p.y = base_y + sin(time * sine_frequency + phase) * sine_amplitude
	elif sine_amplitude > 0.0:
		p.y = base_y + sin(time * sine_frequency + phase) * sine_amplitude
	position = p
	_art.set("time", time)
	_art.queue_redraw()
