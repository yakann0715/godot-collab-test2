extends Node2D
## 収集アイテムのダミーイラスト（原点=中心）。kind: 0星屑 1花。

enum Kind { STAR, FLOWER }

@export var kind: Kind = Kind.STAR
@export var main_color := Color(1, 0.86, 0.3)
@export var glow_color := Color(1, 0.9, 0.4, 0.3)
@export var center_color := Color(1, 0.97, 0.75)
@export var pulse_speed := 4.0
@export var spin_speed := 0.8

var time := 0.0


func _draw() -> void:
	var pulse := 0.8 + 0.2 * sin(time * pulse_speed)
	if kind == Kind.STAR:
		draw_circle(Vector2.ZERO, 17.0 * pulse, glow_color)
		var star := PackedVector2Array()
		for i in 10:
			var a := -PI / 2.0 + float(i) * PI / 5.0 + time * spin_speed
			var r := 13.0 if i % 2 == 0 else 5.5
			star.append(Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(star, main_color)
		draw_circle(Vector2.ZERO, 3.4, center_color)
	else:
		draw_circle(Vector2.ZERO, 16.0 * pulse, glow_color)
		for i in 6:
			var a := float(i) * TAU / 6.0 + time * 0.6
			draw_circle(Vector2(cos(a), sin(a)) * 8.0, 6.0, main_color)
		draw_circle(Vector2.ZERO, 4.6, center_color)
