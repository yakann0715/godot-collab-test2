extends Node2D
## 土嚢バリケード（ガンナーの前・画面下）。原点はバリケード中心付近。

@export var sand_color := Color(0.5, 0.42, 0.29)
@export var sand_dark_color := Color(0.42, 0.35, 0.23)
@export_range(1, 6) var rows := 2
@export_range(1, 16) var columns := 7
@export var bag_size := Vector2(58, 27)
@export var bag_pitch := Vector2(62, 30)


func _draw() -> void:
	for row in rows:
		var y := -34.0 + row * bag_pitch.y
		for i in columns:
			var x := -215.0 + i * bag_pitch.x + (row % 2) * 26.0
			var sb := StyleBoxFlat.new()
			sb.bg_color = sand_color if (i + row) % 2 == 0 else sand_dark_color
			sb.corner_radius_top_left = 14
			sb.corner_radius_top_right = 14
			sb.corner_radius_bottom_left = 14
			sb.corner_radius_bottom_right = 14
			draw_style_box(sb, Rect2(x, y, bag_size.x, bag_size.y))
	draw_rect(Rect2(-225, 24, 450, 8), Color(0, 0, 0, 0.25))
