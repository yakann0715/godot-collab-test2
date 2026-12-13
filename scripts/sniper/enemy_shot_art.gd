extends Node2D
## 敵弾の見た目（発光オーブ）。

@export var glow_color := Color(1, 0.2, 0.2, 0.3)
@export var core_color := Color(1, 0.3, 0.25)
@export var center_color := Color(1, 0.85, 0.7)
@export var glow_radius := 13.0
@export var core_radius := 7.0
@export var center_radius := 3.0


func _draw() -> void:
	draw_circle(Vector2.ZERO, glow_radius, glow_color)
	draw_circle(Vector2.ZERO, core_radius, core_color)
	draw_circle(Vector2.ZERO, center_radius, center_color)
