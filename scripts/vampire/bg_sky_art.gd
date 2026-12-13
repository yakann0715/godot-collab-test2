extends Node2D
## 背景パーツ: 夜空グラデーションと星。

@export var top_color: Color = Color(0.05, 0.04, 0.11)
@export var bottom_color: Color = Color(0.16, 0.08, 0.16)
@export var view_size: Vector2 = Vector2(1280, 720)
@export_range(1, 40) var bands: int = 14
@export_range(0, 200) var star_count: int = 44
@export var star_seed: int = 99
@export var star_area: Rect2 = Rect2(10, 8, 890, 182)

var t := 0.0


func _draw() -> void:
	for i in bands:
		var f := float(i) / float(bands)
		draw_rect(Rect2(0, f * view_size.y, view_size.x, view_size.y / bands + 2.0),
			top_color.lerp(bottom_color, f))
	var rng := RandomNumberGenerator.new()
	rng.seed = star_seed
	for i in star_count:
		var p := Vector2(rng.randf_range(star_area.position.x, star_area.end.x),
			rng.randf_range(star_area.position.y, star_area.end.y))
		draw_circle(p, 1.5, Color(1, 1, 1, 0.3 + 0.3 * sin(t * 2.0 + float(i))))
