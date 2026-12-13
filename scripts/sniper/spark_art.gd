extends Node2D
## ヒット/爆発スパークの見た目（放射状ライン）。

@export var base_radius := 34.0
@export var line_width := 3.5

var life := 1.0 ## 1=発生直後 0=消滅
var color := Color(1, 0.7, 0.3)
var big := 1.0


func _draw() -> void:
	var r := base_radius * big * (1.6 - life)
	for i in 8:
		var ang := float(i) * PI / 4.0 + 0.3
		draw_line(Vector2(cos(ang), sin(ang)) * r * 0.35,
			Vector2(cos(ang), sin(ang)) * r, Color(color.r, color.g, color.b, life), line_width)
	draw_circle(Vector2.ZERO, 8.0 * life * big, Color(1, 0.9, 0.55, life))
