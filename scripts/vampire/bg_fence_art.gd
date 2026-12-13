extends Node2D
## 背景パーツ: 柵と横木。

@export var fence_color: Color = Color(0.1, 0.08, 0.15)
@export var start_x: float = 370.0
@export var end_x: float = 1280.0
@export var spacing: float = 46.0
@export var post_top: float = 236.0
@export var post_height: float = 46.0
@export var rail_rect: Rect2 = Rect2(360, 252, 920, 6)

var t := 0.0


func _draw() -> void:
	var x := start_x
	while x < end_x:
		draw_rect(Rect2(x, post_top, 7, post_height), fence_color)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 2, post_top), Vector2(x + 3, post_top - 14),
			Vector2(x + 9, post_top)]), fence_color)
		x += spacing
	draw_rect(rail_rect, fence_color)
