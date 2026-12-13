extends Node2D
## ガンナー背面イラスト（原点=足元中央）。
## 髪揺れ・呼吸・反動・マズルフラッシュは親（gunner.gd）が値を渡す。

@export var skin_color := Color(0.96, 0.8, 0.66)
@export var hair_color := Color(0.42, 0.24, 0.13)
@export var hair_dark_color := Color(0.33, 0.18, 0.1)
@export var uniform_color := Color(0.14, 0.48, 0.54)
@export var uniform_dark_color := Color(0.09, 0.34, 0.4)
@export var dark_color := Color(0.1, 0.13, 0.18)
@export var rifle_color := Color(0.07, 0.08, 0.1)
@export var flash_color := Color(1, 0.85, 0.35)

var sway := 0.0
var breath := 0.0
var recoil := 0.0
var flash := 0.0


func _rounded(r: Rect2, c: Color, rad := 10) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.corner_radius_top_left = rad
	sb.corner_radius_top_right = rad
	sb.corner_radius_bottom_left = rad
	sb.corner_radius_bottom_right = rad
	draw_style_box(sb, r)


func _draw() -> void:
	var bob := breath * 2.0
	var rec := recoil * 7.0
	# 影
	draw_set_transform(Vector2(0, 6), 0, Vector2(1, 0.28))
	draw_circle(Vector2.ZERO, 74, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# 脚とブーツ
	_rounded(Rect2(-34, -78, 24, 66), dark_color, 8)
	_rounded(Rect2(10, -78, 24, 66), dark_color, 8)
	_rounded(Rect2(-40, -18, 34, 16), Color(0.06, 0.07, 0.09), 6)
	_rounded(Rect2(6, -18, 34, 16), Color(0.06, 0.07, 0.09), 6)
	# コート裾
	draw_colored_polygon(PackedVector2Array([
		Vector2(-46, -150 + bob), Vector2(46, -150 + bob), Vector2(56, -66), Vector2(-56, -66)]), uniform_dark_color)
	# 胴（制服）
	_rounded(Rect2(-48, -208 + bob, 96, 66), uniform_color, 16)
	# ベルトとポーチ
	draw_rect(Rect2(-48, -150 + bob, 96, 10), Color(0.2, 0.16, 0.1))
	_rounded(Rect2(24, -146 + bob, 20, 22), Color(0.3, 0.24, 0.14), 4)
	# バックパック（背中）
	_rounded(Rect2(-30, -202 + bob, 60, 52), Color(0.16, 0.2, 0.24), 10)
	_rounded(Rect2(-30, -202 + bob, 60, 12), Color(0.75, 0.3, 0.25), 5)
	draw_line(Vector2(14, -202 + bob), Vector2(22, -232 + bob), Color(0.6, 0.65, 0.7), 3.0)
	draw_circle(Vector2(22, -234 + bob), 3.5, Color(1, 0.3, 0.25))
	# 腕（右腕はライフルへ、左腕は支えへ）
	draw_line(Vector2(42, -196 + bob), Vector2(74, -158 + bob + rec * 0.4), uniform_color, 17.0)
	draw_line(Vector2(-42, -196 + bob), Vector2(-16, -140 + bob), uniform_color, 17.0)
	draw_circle(Vector2(74, -156 + bob + rec * 0.4), 9, skin_color)
	draw_circle(Vector2(-14, -138 + bob), 9, skin_color)
	# ライフル（背後から右上へ構える）
	var base := Vector2(30, -150 + bob + rec)
	var tip := Vector2(118, -238 + bob + rec)
	draw_line(base, tip, rifle_color, 13.0)
	draw_line(base + Vector2(-14, 8), base + Vector2(8, -2), rifle_color, 16.0) # ストック
	var mid := base.lerp(tip, 0.55)
	draw_line(mid + Vector2(-4, -12), mid + Vector2(10, -18), rifle_color, 7.0) # スコープ
	draw_line(base.lerp(tip, 0.3), base.lerp(tip, 0.3) + Vector2(4, 16), rifle_color, 8.0) # マガジン
	if flash > 0.0:
		var s := 26.0 * flash
		var star := PackedVector2Array()
		for i in 8:
			var ang := float(i) * PI / 4.0 + 0.4
			var r := s if i % 2 == 0 else s * 0.38
			star.append(tip + Vector2(cos(ang), sin(ang)) * r)
		draw_colored_polygon(star, Color(flash_color.r, flash_color.g, flash_color.b, flash))
		draw_circle(tip, 7.0 * flash, Color(1, 0.95, 0.6, flash))
	# 首と頭（後頭部）
	draw_rect(Rect2(-9, -226 + bob, 18, 14), skin_color)
	draw_circle(Vector2(0, -238 + bob), 27, skin_color)
	# 後ろ髪（頭を覆う）＋サイドの毛束
	draw_circle(Vector2(0, -242 + bob), 28, hair_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27, -238 + bob), Vector2(-14, -196 + bob), Vector2(-4, -238 + bob)]), hair_dark_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(27, -238 + bob), Vector2(15, -198 + bob), Vector2(5, -238 + bob)]), hair_dark_color)
	# ポニーテール（揺れる）
	var sw := sway * 13.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-5, -262 + bob), Vector2(11, -262 + bob),
		Vector2(20 + sw, -196 + bob), Vector2(6 + sw, -188 + bob), Vector2(-6 + sw * 0.6, -198 + bob)]), hair_color)
	draw_circle(Vector2(3, -261 + bob), 6, Color(0.3, 0.85, 0.9)) # 髪留め
	# キャップ
	draw_arc(Vector2(0, -246 + bob), 29, PI, TAU, 24, uniform_dark_color, 13.0)
	draw_line(Vector2(-29, -246 + bob), Vector2(29, -246 + bob), uniform_dark_color, 5.0)
