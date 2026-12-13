extends Node2D
## 背景パーツ: 蝋燭（原点=炎の基準位置。配置は.tscnのpositionで調整）。

@export var glow_color: Color = Color(1, 0.7, 0.3, 0.14)
@export var flame_color: Color = Color(1, 0.8, 0.35)
@export var candle_color: Color = Color(0.85, 0.82, 0.75)
@export var glow_radius: float = 26.0
@export var flame_radius: float = 6.0
@export var flicker_speed: float = 7.0

var t := 0.0


func _draw() -> void:
	draw_circle(Vector2(0, 8), glow_radius, glow_color)
	draw_circle(Vector2(0, sin(t * flicker_speed + position.x) * 2.0), flame_radius, flame_color)
	draw_rect(Rect2(-3, 8, 6, 22), candle_color)
