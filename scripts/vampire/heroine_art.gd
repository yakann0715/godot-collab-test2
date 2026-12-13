extends Node2D
## 吸血鬼少女のダミーイラスト（原点=足元中央、scale.x反転前提）。色は@exportで調整可。

@export var skin_color: Color = Color(0.97, 0.88, 0.82)
@export var hair_color: Color = Color(0.75, 0.78, 0.88)
@export var hair_dark_color: Color = Color(0.58, 0.6, 0.74)
@export var dress_color: Color = Color(0.13, 0.1, 0.18)
@export var dress_red_color: Color = Color(0.55, 0.1, 0.16)
@export var eye_color: Color = Color(0.9, 0.12, 0.16)
@export var shadow_radius: float = 34.0

var t := 0.0
var walk := 0.0 # 0=停止、それ以外は歩行位相
var atk := 0.0 # 攻撃モーション 0..1


func _ellipse(c: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	draw_colored_polygon(pts, col)


func _rounded(r: Rect2, c: Color, rad := 8) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(rad)
	draw_style_box(sb, r)


func _draw() -> void:
	var bob := sin(walk * TAU * 2.0) * 2.5 if walk > 0.0 else sin(t * 2.0) * 1.2
	var sway := sin(t * 1.8)
	# 影
	draw_set_transform(Vector2(0, 3), 0, Vector2(1, 0.26))
	draw_circle(Vector2.ZERO, shadow_radius, Color(0, 0, 0, 0.4))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# ツインテール（後ろ・揺れる）
	_ellipse(Vector2(-24, -62 + bob), 10, 34, hair_dark_color, 0.18 + sway * 0.05)
	_ellipse(Vector2(24, -62 + bob), 10, 34, hair_dark_color, -0.18 - sway * 0.05)
	# 脚と靴
	var st := sin(walk * TAU * 2.0) * 6.0 if walk > 0.0 else 0.0
	draw_line(Vector2(-8, -26), Vector2(-9 + st, -4), skin_color, 7.0)
	draw_line(Vector2(8, -26), Vector2(9 - st, -4), skin_color, 7.0)
	_rounded(Rect2(-16 + st, -8, 15, 7), Color(0.3, 0.05, 0.1), 3)
	_rounded(Rect2(2 - st, -8, 15, 7), Color(0.3, 0.05, 0.1), 3)
	# ドレス（裾フリル）
	draw_colored_polygon(PackedVector2Array([
		Vector2(-15, -78 + bob), Vector2(15, -78 + bob),
		Vector2(27, -22), Vector2(17, -28), Vector2(8, -21), Vector2(0, -28),
		Vector2(-8, -21), Vector2(-17, -28), Vector2(-27, -22)]), dress_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-15, -78 + bob), Vector2(15, -78 + bob),
		Vector2(11, -58 + bob), Vector2(-11, -58 + bob)]), dress_red_color)
	draw_circle(Vector2(0, -66 + bob), 4.5, Color(0.85, 0.15, 0.2)) # 胸のリボン石
	# 腕（攻撃時は前方へ大きく振る）
	var arm_end := Vector2(30, -52 + bob)
	if atk > 0.0:
		arm_end = Vector2(26 + sin(atk * PI) * 26.0, -66 + bob + atk * 22.0)
	draw_line(Vector2(-13, -72 + bob), Vector2(-22, -48 + bob + sway), dress_color, 9.0)
	draw_line(Vector2(13, -72 + bob), arm_end, dress_color, 9.0)
	draw_circle(arm_end, 5.5, skin_color)
	if atk > 0.0: # 爪
		for i in 3:
			var cp := arm_end + Vector2(4 + i * 4, -4 + i * 4)
			draw_line(cp, cp + Vector2(9, -3 + i * 2), Color(0.95, 0.95, 1), 2.2)
	# 頭・前髪・サイド毛束
	draw_circle(Vector2(0, -94 + bob), 16.5, skin_color)
	draw_arc(Vector2(0, -96 + bob), 16.5, PI * 0.98, PI * 2.02, 18, hair_color, 11.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, -98 + bob), Vector2(-6, -86 + bob), Vector2(0, -97 + bob),
		Vector2(6, -86 + bob), Vector2(16, -98 + bob), Vector2(16, -106 + bob),
		Vector2(-16, -106 + bob)]), hair_color)
	_ellipse(Vector2(-16, -78 + bob), 5.5, 13, hair_color, 0.15)
	_ellipse(Vector2(16, -78 + bob), 5.5, 13, hair_color, -0.15)
	# 蝙蝠の髪飾り
	var bx := -13.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(bx, -107 + bob), Vector2(bx - 10, -115 + bob), Vector2(bx - 4, -104 + bob)]),
		Color(0.2, 0.1, 0.25))
	draw_colored_polygon(PackedVector2Array([
		Vector2(bx, -107 + bob), Vector2(bx + 10, -115 + bob), Vector2(bx + 4, -104 + bob)]),
		Color(0.2, 0.1, 0.25))
	draw_circle(Vector2(bx, -108 + bob), 2.6, Color(0.85, 0.15, 0.2))
	# 赤い目・牙・頬
	draw_circle(Vector2(-6, -92 + bob), 2.6, eye_color)
	draw_circle(Vector2(6, -92 + bob), 2.6, eye_color)
	draw_arc(Vector2(0, -84 + bob), 5.5, PI * 0.15, PI * 0.85, 10, Color(0.5, 0.15, 0.15), 1.8)
	draw_colored_polygon(PackedVector2Array(
		[Vector2(-4, -83 + bob), Vector2(-2, -83 + bob), Vector2(-3, -79 + bob)]), Color.WHITE)
	draw_colored_polygon(PackedVector2Array(
		[Vector2(2, -83 + bob), Vector2(4, -83 + bob), Vector2(3, -79 + bob)]), Color.WHITE)
	draw_circle(Vector2(-11, -86 + bob), 3.4, Color(1, 0.6, 0.6, 0.55))
	draw_circle(Vector2(11, -86 + bob), 3.4, Color(1, 0.6, 0.6, 0.55))
