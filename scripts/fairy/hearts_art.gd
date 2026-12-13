extends Node2D
## HUD のハート表示。位置・間隔・色はインスペクタで調整できる。

@export var max_hearts := 3
@export var first_position := Vector2(36, 36)
@export var spacing := 42.0
@export var heart_scale := 1.0
@export var filled_color := Color(1, 0.36, 0.48)
@export var empty_color := Color(0.4, 0.35, 0.42, 0.7)

var count := 3


func _heart(center: Vector2, col: Color) -> void:
	var offsets := [
		Vector2(0, 11), Vector2(-13, -1), Vector2(-15, -9), Vector2(-8, -16),
		Vector2(0, -8), Vector2(8, -16), Vector2(15, -9), Vector2(13, -1)]
	var pts := PackedVector2Array()
	for offset in offsets:
		pts.append(center + offset * heart_scale)
	draw_colored_polygon(pts, col)


func _draw() -> void:
	for i in max_hearts:
		var col := filled_color if i < count else empty_color
		_heart(first_position + Vector2(float(i) * spacing, 0), col)
