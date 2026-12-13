extends Node2D
## 背景層: 画面下部の森の梢。スクロールと同速で流れる。

@export var tree_count := 16
@export var spacing := 96.0
@export var wrap_width := 1440.0
@export var wrap_margin := 80.0
@export var ground_rect := Rect2(0, 648, 1280, 72)
@export var ground_color := Color(0.16, 0.42, 0.24)
@export var canopy_y := 668.0
@export var canopy_base_height := 44.0
@export var canopy_height_step := 13.0
@export var canopy_color := Color(0.13, 0.36, 0.2)
@export var canopy_highlight_color := Color(0.2, 0.48, 0.26)

var scroll := 0.0
var time := 0.0


func _draw() -> void:
	draw_rect(ground_rect, ground_color)
	for i in tree_count:
		var x := fposmod(float(i) * spacing - scroll, wrap_width) - wrap_margin
		var h := canopy_base_height + float(i % 4) * canopy_height_step
		draw_circle(Vector2(x, canopy_y), h, canopy_color)
		draw_circle(Vector2(x + 18.0, canopy_y - 12.0), h * 0.6, canopy_highlight_color)
