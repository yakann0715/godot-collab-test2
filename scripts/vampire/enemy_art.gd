extends Node2D
## 敵ダミーイラスト。kind: 0=狩人(松明) 1=幽霊 2=聖騎士。色は@exportで調整可。

@export var hunter_coat_color: Color = Color(0.4, 0.3, 0.18)
@export var ghost_color: Color = Color(0.88, 0.92, 1.0, 0.85)
@export var armor_color: Color = Color(0.62, 0.65, 0.72)
@export var armor_dark_color: Color = Color(0.42, 0.45, 0.52)
@export var cross_color: Color = Color(0.8, 0.15, 0.18)

var kind := 0
var t := 0.0
var phase := 0.0
var flash := 0.0
var hp_frac := 1.0


func _ellipse(c: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 18:
		var a := TAU * float(i) / 18.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	draw_colored_polygon(pts, col)


func _rounded(r: Rect2, c: Color, rad := 7) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(rad)
	draw_style_box(sb, r)


func _draw() -> void:
	var st := sin(t * 7.0 + phase)
	draw_set_transform(Vector2(0, 3), 0, Vector2(1, 0.26))
	draw_circle(Vector2.ZERO, 30 if kind < 2 else 44, Color(0, 0, 0, 0.38))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	match kind:
		0:
			_draw_hunter(st)
		1:
			_draw_ghost()
		2:
			_draw_knight(st)
	if flash > 0.0:
		draw_circle(Vector2(0, -50), 52 if kind == 2 else 40, Color(1, 1, 1, 0.5 * flash))
	# HPバー（聖騎士は常時、他は被弾後）
	if kind == 2 or hp_frac < 1.0:
		var w := 76.0 if kind == 2 else 52.0
		var y := -148.0 if kind == 2 else (-92.0 if kind == 1 else -104.0)
		draw_rect(Rect2(-w / 2, y, w, 8), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-w / 2 + 1, y + 1.5, (w - 2) * clampf(hp_frac, 0.0, 1.0), 5),
			Color(0.4, 1, 0.5) if hp_frac > 0.35 else Color(1, 0.4, 0.3))


func _draw_hunter(st: float) -> void:
	draw_line(Vector2(-7, -30), Vector2(-8 + st * 5.0, -3), Color(0.2, 0.16, 0.12), 8.0)
	draw_line(Vector2(7, -30), Vector2(8 - st * 5.0, -3), Color(0.2, 0.16, 0.12), 8.0)
	_rounded(Rect2(-15, -66, 30, 40), hunter_coat_color, 8)
	draw_line(Vector2(-12, -58), Vector2(-24, -36), hunter_coat_color, 8.0)
	draw_line(Vector2(12, -58), Vector2(24, -44), hunter_coat_color, 8.0)
	# 松明
	draw_line(Vector2(24, -44), Vector2(30, -70), Color(0.4, 0.26, 0.12), 5.0)
	var fl := 0.85 + 0.3 * sin(t * 11.0 + phase)
	draw_circle(Vector2(31, -76), 11 * fl, Color(1, 0.55, 0.15, 0.4))
	_ellipse(Vector2(31, -78), 6, 10 * fl, Color(1, 0.62, 0.18))
	draw_circle(Vector2(31, -76), 3.2, Color(1, 0.9, 0.5))
	# 熊手
	draw_line(Vector2(-24, -36), Vector2(-30, -12), Color(0.5, 0.38, 0.2), 3.5)
	for i in 3:
		draw_line(Vector2(-34 + i * 4, -12), Vector2(-34 + i * 4, -20),
			Color(0.7, 0.72, 0.75), 2.0)
	draw_circle(Vector2(0, -76), 12.5, Color(0.93, 0.76, 0.6))
	_rounded(Rect2(-13, -88, 26, 8), Color(0.3, 0.2, 0.1), 3) # 帽子
	_rounded(Rect2(-8, -98, 16, 12), Color(0.3, 0.2, 0.1), 3)
	draw_circle(Vector2(-4.5, -75), 1.9, Color(0.12, 0.1, 0.1))
	draw_circle(Vector2(4.5, -75), 1.9, Color(0.12, 0.1, 0.1))


func _draw_ghost() -> void:
	var hov := sin(t * 2.6 + phase) * 5.0
	_ellipse(Vector2(0, -52 + hov), 21, 26, ghost_color)
	var pts := PackedVector2Array([Vector2(-21, -48 + hov), Vector2(21, -48 + hov)])
	for i in 5:
		var x := 21.0 - float(i) * 10.5
		pts.append(Vector2(x - 5.0, -16 + hov + sin(t * 6.0 + phase + float(i)) * 4.0))
		pts.append(Vector2(x - 10.0, -24 + hov))
	draw_colored_polygon(pts, ghost_color)
	draw_circle(Vector2(-7, -56 + hov), 3.4, Color(0.1, 0.12, 0.25))
	draw_circle(Vector2(7, -56 + hov), 3.4, Color(0.1, 0.12, 0.25))
	_ellipse(Vector2(0, -44 + hov), 4.5, 6.5, Color(0.1, 0.12, 0.25))


func _draw_knight(st: float) -> void:
	draw_line(Vector2(-11, -38), Vector2(-12 + st * 4.0, -4), armor_dark_color, 12.0)
	draw_line(Vector2(11, -38), Vector2(12 - st * 4.0, -4), armor_dark_color, 12.0)
	_rounded(Rect2(-25, -92, 50, 58), armor_color, 10)
	_rounded(Rect2(-25, -92, 50, 14), armor_dark_color, 7)
	draw_colored_polygon(PackedVector2Array(
		[Vector2(-4, -84), Vector2(4, -84), Vector2(4, -48), Vector2(-4, -48)]), cross_color)
	draw_colored_polygon(PackedVector2Array(
		[Vector2(-11, -62), Vector2(11, -62), Vector2(11, -56), Vector2(-11, -56)]), cross_color)
	# 大剣
	draw_line(Vector2(24, -70), Vector2(38, -34), armor_color, 10.0)
	draw_line(Vector2(36, -36), Vector2(52, -86), Color(0.85, 0.88, 0.92), 7.0)
	draw_line(Vector2(28, -48), Vector2(46, -40), Color(0.85, 0.7, 0.3), 5.0)
	# 兜
	_rounded(Rect2(-17, -122, 34, 32), armor_color, 9)
	draw_rect(Rect2(-13, -108, 26, 5), Color(0.1, 0.1, 0.14))
	draw_colored_polygon(PackedVector2Array(
		[Vector2(-3, -122), Vector2(0, -140), Vector2(4, -122)]), cross_color)
