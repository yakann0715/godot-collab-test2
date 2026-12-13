extends Node2D
## 敵ロボット/ドローンの2Dイラスト（原点=足元中央）。
## 実素材に差し替えたときは show_body=false でHPバーと被弾フラッシュだけ残す。

@export var hull_color := Color(0.32, 0.36, 0.45)
@export var hull_light_color := Color(0.42, 0.47, 0.56)
@export var dark_color := Color(0.16, 0.18, 0.24)
@export var core_color := Color(1, 0.6, 0.15)
@export var eye_color := Color(1, 0.16, 0.16)
@export var hp_bar_ok_color := Color(0.35, 1, 0.45)
@export var hp_bar_low_color := Color(1, 0.4, 0.3)
@export_range(0.0, 1.0) var hp_bar_low_threshold := 0.35

var hp_frac := 1.0
var flash := 0.0
var time := 0.0
var phase := 0.0
var show_body := true


func _rounded(r: Rect2, c: Color, rad := 8) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.corner_radius_top_left = rad
	sb.corner_radius_top_right = rad
	sb.corner_radius_bottom_left = rad
	sb.corner_radius_bottom_right = rad
	draw_style_box(sb, r)


func _draw() -> void:
	var hov := sin(time * 2.4 + phase) * 4.0
	if show_body:
		# 影
		draw_set_transform(Vector2(0, 4), 0, Vector2(1, 0.25))
		draw_circle(Vector2.ZERO, 46, Color(0, 0, 0, 0.32))
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		# 脚（歩行ポーズで交互）
		var st := sin(time * 6.0 + phase) * 8.0
		_rounded(Rect2(-26 + st, -44, 15, 42), dark_color, 6)
		_rounded(Rect2(11 - st, -44, 15, 42), dark_color, 6)
		# 胴体
		_rounded(Rect2(-40, -128 + hov, 80, 88), hull_color, 12)
		_rounded(Rect2(-40, -128 + hov, 80, 16), hull_light_color, 8)
		# コア（脈動発光）
		var pulse := 0.75 + 0.25 * sin(time * 5.0 + phase)
		draw_circle(Vector2(0, -88 + hov), 15, Color(core_color.r, 0.45, 0.1, 0.35 * pulse))
		draw_circle(Vector2(0, -88 + hov), 9, core_color)
		draw_circle(Vector2(0, -88 + hov), 4, Color(1, 0.9, 0.5))
		# 腕＝キャノン
		_rounded(Rect2(-58, -118 + hov, 15, 58), dark_color, 6)
		_rounded(Rect2(43, -118 + hov, 15, 58), dark_color, 6)
		draw_circle(Vector2(-50, -56 + hov), 7, Color(0.08, 0.08, 0.1))
		draw_circle(Vector2(50, -56 + hov), 7, Color(0.08, 0.08, 0.1))
		# 頭と赤い目
		_rounded(Rect2(-24, -168 + hov, 48, 42), dark_color, 9)
		var eye_a := 0.7 + 0.3 * sin(time * 3.0 + phase)
		draw_rect(Rect2(-17, -152 + hov, 34, 7), Color(eye_color.r, eye_color.g, eye_color.b, eye_a))
		# アンテナと点滅灯
		draw_line(Vector2(14, -168 + hov), Vector2(22, -192 + hov), Color(0.6, 0.65, 0.7), 3.0)
		draw_circle(Vector2(22, -195 + hov), 4, Color(1, 0.25, 0.2, 0.4 + 0.6 * absf(sin(time * 2.6 + phase))))
	# 被弾フラッシュ
	if flash > 0.0:
		_rounded(Rect2(-42, -170 + hov, 84, 132), Color(1, 1, 1, 0.55 * flash), 12)
	# HPバー
	draw_rect(Rect2(-42, -208 + hov, 84, 9), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-40, -206 + hov, 80 * clampf(hp_frac, 0.0, 1.0), 5),
		hp_bar_ok_color if hp_frac > hp_bar_low_threshold else hp_bar_low_color)
