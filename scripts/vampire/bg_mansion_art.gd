extends Node2D
## 背景パーツ: 洋館シルエットと窓明かり（絶対座標で描画、色は@export）。

@export var silhouette_color: Color = Color(0.07, 0.05, 0.12)
@export var window_color: Color = Color(1, 0.72, 0.3, 0.75)
@export var body_rect: Rect2 = Rect2(30, 130, 300, 150)
@export var tower_rect: Rect2 = Rect2(140, 74, 34, 60)
@export var window_size: Vector2 = Vector2(15, 22)

var t := 0.0


func _draw() -> void:
	draw_rect(body_rect, silhouette_color)
	draw_colored_polygon(PackedVector2Array(
		[Vector2(16, 132), Vector2(180, 52), Vector2(344, 132)]), silhouette_color)
	draw_rect(tower_rect, silhouette_color)
	draw_colored_polygon(PackedVector2Array(
		[Vector2(134, 76), Vector2(157, 44), Vector2(180, 76)]), silhouette_color)
	for wy in [168, 208, 244]:
		for wx in [70, 130, 200, 262]:
			if (wx + wy) % 3 != 0:
				draw_rect(Rect2(wx, wy, window_size.x, window_size.y), window_color)
