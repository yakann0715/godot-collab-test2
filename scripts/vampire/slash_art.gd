extends Node2D
## 斬撃エフェクト（原点=少女の足元、scale.x反転前提）。

@export var main_color: Color = Color(0.95, 0.85, 1.0)
@export var sub_color: Color = Color(1, 0.35, 0.4)
@export var center: Vector2 = Vector2(16, -58)
@export var radius: float = 74.0
@export var sub_radius: float = 52.0
@export var outer_radius: float = 92.0

var life := 1.0


func _draw() -> void:
	draw_arc(center, radius, -1.25, 0.75, 26,
		Color(main_color, life), 13.0 * life + 2.0)
	draw_arc(center, sub_radius, -1.05, 0.6, 22, Color(sub_color, life * 0.8), 7.0)
	draw_arc(center, outer_radius, -1.35, 0.5, 26, Color(1, 1, 1, life * 0.5), 4.0)
