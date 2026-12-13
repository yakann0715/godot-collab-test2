extends Node2D
## 中景〜地面アート: 地面・レーンガイド・瓦礫・壊れた壁。

@export var ground_color := Color(0.16, 0.15, 0.17)
@export var ground_edge_color := Color(0.24, 0.22, 0.22)
@export var lane_line_color := Color(0.5, 0.48, 0.4, 0.55)
@export var rubble_color := Color(0.11, 0.11, 0.13)
@export var wall_color := Color(0.12, 0.12, 0.17)
@export var ground_top_y := 322.0

var time := 0.0


func _draw() -> void:
	# 地面
	draw_rect(Rect2(-260, ground_top_y, 1800, 480), ground_color)
	draw_rect(Rect2(-260, ground_top_y, 1800, 10), ground_edge_color)
	# レーンのガイドライン（奥へ収束）
	for lx in [370.0, 910.0]:
		draw_line(Vector2(lx, 720), Vector2(640 + (lx - 640) * 0.34, 330), lane_line_color, 3.0)
	for i in 7:
		var f := float(i) / 7.0
		var y := 348.0 + pow(f, 1.6) * 350.0
		draw_line(Vector2(120 - f * 60, y), Vector2(1160 + f * 60, y), Color(0, 0, 0, 0.13), 2.0)
	# 瓦礫や岩
	draw_colored_polygon(PackedVector2Array([Vector2(90, 470), Vector2(150, 420), Vector2(215, 470)]), rubble_color)
	draw_colored_polygon(PackedVector2Array([Vector2(1080, 520), Vector2(1160, 455), Vector2(1245, 520)]), rubble_color)
	draw_colored_polygon(PackedVector2Array([Vector2(180, 610), Vector2(235, 565), Vector2(295, 610)]), Color(0.13, 0.12, 0.14))
	# 壊れた壁（左右）
	draw_rect(Rect2(-240, 300, 210, 190), wall_color)
	draw_rect(Rect2(1310, 285, 210, 205), wall_color)
	draw_rect(Rect2(-240, 300, 210, 16), Color(0.2, 0.18, 0.2))
