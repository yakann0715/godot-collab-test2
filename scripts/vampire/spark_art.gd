extends Node2D
## 命中スパーク。

@export var base_radius: float = 26.0

var life := 1.0
var col := Color(1, 0.5, 0.4)
var big := 1.0


func _draw() -> void:
	var r := base_radius * big * (1.7 - life)
	for i in 6:
		var ang := float(i) * PI / 3.0 + 0.3
		var dir := Vector2(cos(ang), sin(ang))
		draw_line(dir * r * 0.3, dir * r, Color(col.r, col.g, col.b, life), 3.0)
	draw_circle(Vector2.ZERO, 5.5 * life * big, Color(1, 0.9, 0.7, life))
