extends Node2D
## 背景パーツ: 中庭の床（石畳の遠近線）とアリーナ枠。

@export var floor_color: Color = Color(0.13, 0.1, 0.13)
@export var edge_color: Color = Color(0.22, 0.17, 0.2)
@export var line_color: Color = Color(0, 0, 0, 0.22)
@export var floor_rect: Rect2 = Rect2(0, 282, 1280, 438)
@export var arena_rect: Rect2 = Rect2(56, 128, 1168, 540)
@export var arena_frame_color: Color = Color(0.9, 0.3, 0.3, 0.16)

var t := 0.0


func _draw() -> void:
	draw_rect(floor_rect, floor_color)
	draw_rect(Rect2(floor_rect.position.x, floor_rect.position.y, floor_rect.size.x, 8), edge_color)
	for i in 9:
		var y := 330.0 + float(i * i) * 5.2 + float(i) * 22.0
		if y < 716.0:
			draw_line(Vector2(0, y), Vector2(1280, y), line_color, 2.0)
	for i in 11:
		var x0 := 80.0 + float(i) * 112.0
		draw_line(Vector2(640 + (x0 - 640) * 0.55, 290), Vector2(x0, 720),
			Color(0, 0, 0, 0.18), 2.0)
	draw_rect(arena_rect, arena_frame_color, false, 2.0)
