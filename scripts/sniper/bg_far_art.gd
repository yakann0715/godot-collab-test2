extends Node2D
## 遠景アート: 夜空・星・三日月・廃墟ビル群（パララックス最奥）。
## 色と配置は @export で調整できる。time は親（background.gd）が進める。

@export var sky_top_color := Color(0.05, 0.08, 0.18)
@export var sky_bottom_color := Color(0.24, 0.2, 0.34)
@export var moon_color := Color(0.92, 0.9, 0.78)
@export var moon_shadow_color := Color(0.16, 0.15, 0.3)
@export var silhouette_color := Color(0.09, 0.11, 0.2)
@export var window_color := Color(1.0, 0.8, 0.4, 0.5)
@export var horizon_y := 330.0
@export var moon_position := Vector2(1050, 92)
@export var moon_radius := 42.0
@export_range(0, 200) var star_count := 60

var time := 0.0


func _draw() -> void:
	# 空のグラデーション（帯で近似）
	var bands := 14
	for i in bands:
		var f := float(i) / float(bands)
		var c := sky_top_color.lerp(sky_bottom_color, f)
		draw_rect(Rect2(-260, -80 + f * 400.0, 1800, 400.0 / bands + 2.0), c)
	# 星（明滅）
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in star_count:
		var p := Vector2(rng.randf_range(-240, 1520), rng.randf_range(-60, 210))
		var a := 0.35 + 0.4 * sin(time * 1.7 + float(i) * 1.3)
		draw_circle(p, 1.6, Color(1, 1, 1, clampf(a, 0.1, 0.8)))
	# 三日月
	draw_circle(moon_position, moon_radius, moon_color)
	draw_circle(moon_position + Vector2(-18, -12), moon_radius - 2.0, moon_shadow_color)
	# 遠景の廃墟ビル群と窓明かり
	var xs := [-220.0, -60.0, 130.0, 330.0, 520.0, 760.0, 980.0, 1180.0, 1360.0]
	var hs := [150.0, 210.0, 120.0, 240.0, 165.0, 225.0, 140.0, 195.0, 155.0]
	var ws := [150.0, 170.0, 180.0, 160.0, 210.0, 190.0, 170.0, 180.0, 170.0]
	for i in xs.size():
		draw_rect(Rect2(xs[i], horizon_y - hs[i], ws[i], hs[i]), silhouette_color)
		for wy in range(int(horizon_y - hs[i]) + 18, int(horizon_y) - 15, 26):
			for wx in range(int(xs[i]) + 14, int(xs[i] + ws[i]) - 12, 30):
				if (wx * 7 + wy * 13) % 5 == 0:
					draw_rect(Rect2(wx, wy, 7, 9), window_color)
