extends Node2D
## 血の雫のダミーイラスト。

@export var glow_color: Color = Color(0.85, 0.15, 0.2, 0.3)
@export var drop_color: Color = Color(0.8, 0.1, 0.16)
@export var highlight_color: Color = Color(1, 0.55, 0.55)
@export var glow_radius: float = 13.0

var t := 0.0


func _draw() -> void:
	var p := 0.85 + 0.15 * sin(t * 5.0)
	draw_circle(Vector2.ZERO, glow_radius * p, glow_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -11), Vector2(7, 2), Vector2(5, 8), Vector2(0, 11),
		Vector2(-5, 8), Vector2(-7, 2)]), drop_color)
	draw_circle(Vector2(-2.5, 1), 2.4, highlight_color)
