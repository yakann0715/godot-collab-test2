extends Node2D
## 妖精のダミーイラスト（原点=中心）。羽ばたき・髪とスカートの揺れ・杖の星。
## 実素材 fairy_heroine.png があるときは親がこのノードを隠して Sprite2D を出す。

@export var skin_color := Color(0.98, 0.83, 0.68)
@export var hair_color := Color(0.45, 0.85, 0.62)
@export var hair_dark_color := Color(0.32, 0.68, 0.48)
@export var dress_color := Color(0.98, 0.55, 0.72)
@export var dress_dark_color := Color(0.9, 0.4, 0.6)
@export var wing_color := Color(0.75, 0.95, 1.0, 0.55)
@export var wing_far_color := Color(0.75, 0.95, 1.0, 0.4)
@export var shoe_color := Color(0.85, 0.3, 0.45)
@export var wand_color := Color(0.55, 0.36, 0.18)
@export var star_color := Color(1, 0.85, 0.3)
@export var eye_color := Color(0.15, 0.12, 0.2)
@export var cheek_color := Color(1, 0.6, 0.6, 0.6)
@export var flower_petal_color := Color(1, 0.65, 0.8)
@export var flower_center_color := Color(1, 0.9, 0.4)
@export var flap_speed := 17.0
@export var sway_speed := 2.6

var time := 0.0


func _ellipse(center: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	draw_colored_polygon(pts, col)


func _star(center: Vector2, outer: float, inner: float) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + float(i) * PI / 5.0
		var r := outer if i % 2 == 0 else inner
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, star_color)


func _draw() -> void:
	var flap := sin(time * flap_speed)
	var sway := sin(time * sway_speed)
	var wing_angle := flap * 0.38
	# 羽（体の後ろ、羽ばたきで上下）
	_ellipse(Vector2(-16, -14), 30, 11, wing_color, -0.7 - wing_angle)
	_ellipse(Vector2(-20, 2), 24, 9, wing_color, -0.15 - wing_angle * 0.6)
	_ellipse(Vector2(14, -16), 26, 10, wing_far_color, 0.6 + wing_angle)
	# 脚と靴（ぶらぶら揺れる）
	var leg_swing := sway * 3.0
	draw_line(Vector2(-7, 22), Vector2(-9 + leg_swing, 40), skin_color, 7.0)
	draw_line(Vector2(7, 22), Vector2(9 - leg_swing, 40), skin_color, 7.0)
	draw_circle(Vector2(-10 + leg_swing, 42), 5, shoe_color)
	draw_circle(Vector2(10 - leg_swing, 42), 5, shoe_color)
	# ドレス（ひらひら裾）
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13, -6), Vector2(13, -6),
		Vector2(21 + sway * 2.0, 24), Vector2(7, 17), Vector2(0, 25),
		Vector2(-8, 17), Vector2(-21 + sway * 2.0, 24)]), dress_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13, -6), Vector2(13, -6), Vector2(10, 4), Vector2(-10, 4)]), dress_dark_color)
	# 腕と杖
	draw_line(Vector2(11, -2), Vector2(24, 10), skin_color, 6.0)
	draw_line(Vector2(-11, -2), Vector2(-19, 8 + sway * 2.0), skin_color, 6.0)
	draw_line(Vector2(24, 12), Vector2(34, -14), wand_color, 3.5)
	_star(Vector2(35, -18), 10.0, 4.2)
	# 頭・髪・顔
	draw_circle(Vector2(0, -20), 14.5, skin_color)
	draw_arc(Vector2(0, -21), 14.5, PI * 0.95, PI * 2.05, 18, hair_color, 9.0)
	_ellipse(Vector2(-13, -8 + sway), 5.5, 12, hair_dark_color, 0.25)
	_ellipse(Vector2(13, -8 - sway), 5.5, 12, hair_dark_color, -0.25)
	draw_circle(Vector2(-6, -19), 2.1, eye_color)
	draw_circle(Vector2(6, -19), 2.1, eye_color)
	draw_circle(Vector2(-9, -14), 3.0, cheek_color)
	draw_circle(Vector2(9, -14), 3.0, cheek_color)
	# 花飾り
	for i in 5:
		var a := float(i) * TAU / 5.0
		draw_circle(Vector2(-9, -31) + Vector2(cos(a), sin(a)) * 4.4, 3.4, flower_petal_color)
	draw_circle(Vector2(-9, -31), 2.6, flower_center_color)
