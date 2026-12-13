extends Node2D
## バーチャルスティック表示（HUD内）。待機位置は.tscnのpositionで調整。

@export var idle_radius: float = 52.0
@export var active_radius: float = 56.0
@export var knob_radius: float = 24.0

var active := false
var base := Vector2.ZERO
var knob := Vector2.ZERO


func _draw() -> void:
	if not active:
		draw_circle(Vector2.ZERO, idle_radius, Color(1, 1, 1, 0.07))
		draw_arc(Vector2.ZERO, idle_radius, 0, TAU, 32, Color(1, 1, 1, 0.25), 2.0)
		draw_circle(Vector2.ZERO, 22, Color(1, 1, 1, 0.12))
		return
	var b := base - position
	var k := knob - position
	draw_circle(b, active_radius, Color(1, 1, 1, 0.1))
	draw_arc(b, active_radius, 0, TAU, 36, Color(1, 1, 1, 0.4), 2.5)
	draw_circle(k, knob_radius, Color(1, 1, 1, 0.35))
