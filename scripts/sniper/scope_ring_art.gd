extends Node2D
## スコープの円形ビネットと十字目盛（HUDレイヤー内）。
## center は親（hud.gd）がクロスヘア位置に合わせて更新する。

@export var radius := 265.0
@export var ring_color := Color(0.45, 1, 0.95, 0.8)
@export var tick_color := Color(0.45, 1, 0.95, 0.85)
@export var vignette_color := Color(0, 0, 0, 0.9)
@export var vignette_width := 150.0

var center := Vector2(640, 360)


func _draw() -> void:
	draw_arc(center, radius, 0, TAU, 72, vignette_color, vignette_width)
	draw_arc(center, radius - 76, 0, TAU, 72, ring_color, 2.5)
	# 十字目盛
	draw_line(center + Vector2(-radius + 70, 0), center + Vector2(-52, 0), tick_color, 2.0)
	draw_line(center + Vector2(52, 0), center + Vector2(radius - 70, 0), tick_color, 2.0)
	draw_line(center + Vector2(0, -radius + 70), center + Vector2(0, -52), tick_color, 2.0)
	draw_line(center + Vector2(0, 52), center + Vector2(0, radius - 70), tick_color, 2.0)
