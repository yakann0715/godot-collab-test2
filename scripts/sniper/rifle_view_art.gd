extends Node2D
## 照準時の一人称ライフル描画（HUDレイヤー内・画面右下）。

@export var gun_color := Color(0.08, 0.09, 0.11)
@export var gun_light_color := Color(0.16, 0.18, 0.22)
@export var lens_color := Color(0.25, 0.7, 0.85)
@export var glove_color := Color(0.12, 0.3, 0.34)
@export var skin_color := Color(0.96, 0.8, 0.66)
@export var recoil_px := 10.0

var recoil := 0.0


func _draw() -> void:
	var rec := recoil * recoil_px
	# 本体（右下から中央下へ伸びる）
	draw_colored_polygon(PackedVector2Array([
		Vector2(60 + rec, 150 + rec), Vector2(330 + rec, 26 + rec),
		Vector2(356 + rec, 52 + rec), Vector2(96 + rec, 196 + rec)]), gun_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(96 + rec, 196 + rec), Vector2(356 + rec, 52 + rec),
		Vector2(372 + rec, 92 + rec), Vector2(140 + rec, 226 + rec)]), gun_light_color)
	# スコープ筒
	draw_line(Vector2(150 + rec, 96 + rec), Vector2(268 + rec, 34 + rec), gun_light_color, 20.0)
	draw_circle(Vector2(272 + rec, 33 + rec), 13, lens_color)
	# マガジンとグリップ、手（グローブ）
	draw_colored_polygon(PackedVector2Array([
		Vector2(210 + rec, 108 + rec), Vector2(238 + rec, 96 + rec),
		Vector2(252 + rec, 150 + rec), Vector2(224 + rec, 162 + rec)]), gun_color)
	draw_circle(Vector2(168 + rec, 168 + rec), 20, glove_color)
	draw_circle(Vector2(168 + rec, 162 + rec), 15, skin_color)
