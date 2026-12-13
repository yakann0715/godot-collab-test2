extends Node2D
## 背景パーツ: 紅い月（原点=月中心。配置は.tscnのpositionで調整）。

@export var glow_color: Color = Color(0.75, 0.16, 0.14, 0.25)
@export var moon_color: Color = Color(0.82, 0.22, 0.18)
@export var shade_color: Color = Color(0.7, 0.15, 0.13)
@export var glow_radius: float = 92.0
@export var moon_radius: float = 68.0
@export var shade_radius: float = 60.0
@export var shade_offset: Vector2 = Vector2(-22, -20)
@export var pulse_speed: float = 1.3

var t := 0.0


func _draw() -> void:
	var pulse := 0.9 + 0.1 * sin(t * pulse_speed)
	draw_circle(Vector2.ZERO, glow_radius * pulse, glow_color)
	draw_circle(Vector2.ZERO, moon_radius, moon_color)
	draw_circle(shade_offset, shade_radius, shade_color)
