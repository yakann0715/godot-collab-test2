extends Node2D
## 背景層: 森の手前の花畑の点描。

@export var flower_count := 22
@export var spacing := 67.0
@export var start_offset := 20.0
@export var parallax := 1.05
@export var wrap_width := 1340.0
@export var wrap_margin := 30.0
@export var base_y := 700.0
@export var y_step := 9.0
@export var radius := 3.4
@export var colors: Array[Color] = [Color(1, 0.6, 0.75), Color(1, 0.9, 0.4), Color(0.75, 0.7, 1)]

var scroll := 0.0
var time := 0.0


func _draw() -> void:
	if colors.is_empty():
		return
	for i in flower_count:
		var x := fposmod(float(i) * spacing + start_offset - scroll * parallax, wrap_width) - wrap_margin
		draw_circle(Vector2(x, base_y - float(i % 3) * y_step), radius, colors[i % colors.size()])
