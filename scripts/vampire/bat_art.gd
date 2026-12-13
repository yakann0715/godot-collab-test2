extends Node2D
## 蝙蝠（ダッシュ残像・必殺演出）。

@export var body_color: Color = Color(0.16, 0.1, 0.22, 0.9)
@export var eye_color: Color = Color(1, 0.3, 0.3)
@export var flap_speed: float = 16.0

var t := 0.0


func _draw() -> void:
	var fl := sin(t * flap_speed) * 5.0
	draw_colored_polygon(PackedVector2Array(
		[Vector2(-2, -1), Vector2(-18, -8 - fl), Vector2(-6, 6)]), body_color)
	draw_colored_polygon(PackedVector2Array(
		[Vector2(2, -1), Vector2(18, -8 - fl), Vector2(6, 6)]), body_color)
	draw_circle(Vector2.ZERO, 4.5, body_color)
	draw_circle(Vector2(-1.5, -1), 1.0, eye_color)
	draw_circle(Vector2(1.5, -1), 1.0, eye_color)
