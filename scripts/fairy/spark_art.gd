extends Node2D
## スパーク/軌跡の描画。life は 1→0 で縮んで消える。

var life := 1.0
var color := Color(1, 0.9, 0.5)
var size_scale := 1.0


func _draw() -> void:
	var r := 20.0 * size_scale * (1.7 - life)
	for i in 6:
		var ang := float(i) * PI / 3.0 + 0.4
		var dir := Vector2(cos(ang), sin(ang))
		draw_line(dir * r * 0.3, dir * r, Color(color.r, color.g, color.b, life), 2.6)
	draw_circle(Vector2.ZERO, 4.5 * life * size_scale, Color(1, 0.97, 0.8, life))
