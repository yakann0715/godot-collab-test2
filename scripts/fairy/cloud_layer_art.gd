extends Node2D
## 背景層: 流れる雲。遠雲・近雲は同じシーンを2つ置き、パラメータで差をつける。

@export var cloud_count := 6
@export var spacing := 260.0
@export var start_offset := 80.0
@export var parallax := 0.25
@export var wrap_width := 1560.0
@export var wrap_margin := 180.0
@export var base_y := 70.0
@export var y_step := 54.0
@export var y_cycle := 3
@export var y_index_offset := 0
@export var cloud_scale := 0.8
@export var cloud_color := Color(1, 1, 1, 0.55)

var scroll := 0.0
var time := 0.0


func _puff(center: Vector2, rx: float, ry: float) -> void:
	var pts := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, cloud_color)


func _cloud(x: float, y: float, s: float) -> void:
	_puff(Vector2(x, y), 52.0 * s, 20.0 * s)
	_puff(Vector2(x - 30.0 * s, y + 5.0 * s), 32.0 * s, 14.0 * s)
	_puff(Vector2(x + 32.0 * s, y + 4.0 * s), 36.0 * s, 15.0 * s)
	_puff(Vector2(x + 2.0 * s, y - 12.0 * s), 30.0 * s, 15.0 * s)


func _draw() -> void:
	for i in cloud_count:
		var x := fposmod(float(i) * spacing + start_offset - scroll * parallax, wrap_width) - wrap_margin
		var y := base_y + float((i + y_index_offset) % y_cycle) * y_step
		_cloud(x, y, cloud_scale)
