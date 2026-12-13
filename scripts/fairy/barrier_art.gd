extends Node2D
## 「まもりの羽根」バリアの泡（原点=妖精の中心）。

@export var base_radius := 52.0
@export var pulse_amplitude := 3.0
@export var pulse_speed := 5.0
@export var fill_color := Color(0.55, 0.9, 1.0, 0.16)
@export var ring_color := Color(0.6, 0.95, 1.0, 0.75)
@export var arc_color := Color(1, 1, 1, 0.5)

var time := 0.0


func _draw() -> void:
	var r := base_radius + sin(time * pulse_speed) * pulse_amplitude
	draw_circle(Vector2.ZERO, r, fill_color)
	draw_arc(Vector2.ZERO, r, 0, TAU, 40, ring_color, 3.0)
	draw_arc(Vector2.ZERO, r * 0.8, time * 1.5, time * 1.5 + 4.2, 30, arc_color, 2.0)
