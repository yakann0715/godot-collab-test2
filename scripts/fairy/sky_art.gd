extends Node2D
## 背景層: 空のグラデーションと太陽。色・位置はインスペクタで調整できる。

@export var sky_top_color := Color(0.36, 0.62, 0.92)
@export var sky_bottom_color := Color(0.98, 0.83, 0.6)
@export var gradient_bands := 16
@export var view_size := Vector2(1280, 720)
@export var sun_position := Vector2(1150, 96)
@export var sun_radius := 46.0
@export var sun_color := Color(1, 0.95, 0.62)
@export var sun_glow_radius := 66.0
@export var sun_glow_color := Color(1, 0.9, 0.5, 0.25)

var scroll := 0.0
var time := 0.0


func _draw() -> void:
	for i in gradient_bands:
		var f := float(i) / float(gradient_bands)
		var band_h := view_size.y / float(gradient_bands)
		draw_rect(
			Rect2(0, f * view_size.y, view_size.x, band_h + 2.0),
			sky_top_color.lerp(sky_bottom_color, f))
	draw_circle(sun_position, sun_glow_radius, sun_glow_color)
	draw_circle(sun_position, sun_radius, sun_color)
