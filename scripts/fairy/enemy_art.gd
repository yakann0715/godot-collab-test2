extends Node2D
## 敵のダミーイラスト（原点=中心）。kind: 0カラス 1コウモリ 2嵐雲 3ハチ。
## 種類ごとに独立シーン（enemy_crow.tscn 等）があり、kind と色は各 .tscn に保存される。
## 旧コードにあった flash（被弾フラッシュ）は点灯させる処理がなく未使用だったため削除した。

enum Kind { CROW, BAT, CLOUD, BEE }

@export var kind: Kind = Kind.CROW
@export var body_color := Color(0.13, 0.13, 0.2)
@export var body_dark_color := Color(0.33, 0.36, 0.45)
@export var accent_color := Color(1, 0.7, 0.2)
@export var eye_color := Color(1, 0.25, 0.2)
@export var flap_speed := 13.0

var time := 0.0
var phase := 0.0


func _ellipse(center: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	draw_colored_polygon(pts, col)


func _draw() -> void:
	var flap := sin(time * flap_speed + phase)
	match kind:
		Kind.CROW:
			_draw_crow(flap)
		Kind.BAT:
			_draw_bat(flap)
		Kind.CLOUD:
			_draw_cloud()
		Kind.BEE:
			_draw_bee(flap)


func _draw_crow(flap: float) -> void:
	_ellipse(Vector2(-8, -16), 17, 12, body_color, -0.5 - flap * 0.35) # 翼
	_ellipse(Vector2(0, 0), 21, 13, body_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(16, -4), Vector2(30, 4), Vector2(15, 6)]), body_color) # 尾
	draw_circle(Vector2(-17, -6), 10, body_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-26, -6), Vector2(-36, -3), Vector2(-26, -1)]), accent_color) # くちばし
	draw_circle(Vector2(-19, -8), 2.6, eye_color)


func _draw_bat(flap: float) -> void:
	var wing_y := flap * 9.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-5, -2), Vector2(-31, -15 - wing_y), Vector2(-13, 8)]), body_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13, 8), Vector2(-31, -15 - wing_y), Vector2(-30, 3 - wing_y)]), body_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(5, -2), Vector2(31, -15 - wing_y), Vector2(13, 8)]), body_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(13, 8), Vector2(31, -15 - wing_y), Vector2(30, 3 - wing_y)]), body_color)
	_ellipse(Vector2(0, 0), 11, 13, body_color)
	draw_circle(Vector2(-8, -13), 4.5, body_color) # 耳
	draw_circle(Vector2(8, -13), 4.5, body_color)
	draw_circle(Vector2(-4, -3), 2.2, eye_color)
	draw_circle(Vector2(4, -3), 2.2, eye_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-3, 3), Vector2(-1, 7), Vector2(0, 3)]), Color.WHITE) # 牙
	draw_colored_polygon(PackedVector2Array([
		Vector2(3, 3), Vector2(1, 7), Vector2(0, 3)]), Color.WHITE)


func _draw_cloud() -> void:
	_ellipse(Vector2(0, 4), 40, 20, body_dark_color)
	_ellipse(Vector2(-20, -4), 24, 17, body_color)
	_ellipse(Vector2(16, -8), 27, 19, body_color)
	_ellipse(Vector2(0, -14), 20, 14, body_color)
	draw_line(Vector2(-16, -6), Vector2(-6, -3), eye_color, 3.5) # 怒り眉
	draw_line(Vector2(16, -6), Vector2(6, -3), eye_color, 3.5)
	draw_circle(Vector2(-10, 1), 3.2, accent_color)
	draw_circle(Vector2(10, 1), 3.2, accent_color)
	draw_arc(Vector2(0, 14), 7, PI * 1.15, PI * 1.85, 10, eye_color, 3.0) # への字口
	var bolt := PackedVector2Array([
		Vector2(2, 18), Vector2(-6, 34), Vector2(1, 33),
		Vector2(-4, 46), Vector2(10, 28), Vector2(3, 29)])
	var bolt_alpha := 0.65 + 0.35 * sin(time * 9.0 + phase)
	draw_colored_polygon(bolt, Color(accent_color.r, accent_color.g, accent_color.b, bolt_alpha))


func _draw_bee(flap: float) -> void:
	_ellipse(Vector2(-2, -13), 13, 6, Color(1, 1, 1, 0.65), -0.4 - flap * 0.2) # 羽
	_ellipse(Vector2(6, -13), 11, 5, Color(1, 1, 1, 0.5), 0.4 + flap * 0.2)
	_ellipse(Vector2(0, 0), 17, 12, body_color)
	draw_rect(Rect2(-6, -11, 6, 22), body_dark_color) # 縞
	draw_rect(Rect2(5, -10, 5, 20), body_dark_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(16, -2), Vector2(26, 1), Vector2(16, 4)]), body_dark_color) # 針（後方）
	draw_circle(Vector2(-11, -3), 2.8, eye_color)
