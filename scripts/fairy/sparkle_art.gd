extends Node2D
## 背景層: 空に漂うきらめき粒子（固定シードで毎回同じ配置）。

@export var particle_count := 36
@export var seed_value := 42
@export var parallax := 1.4
@export var view_width := 1280.0
@export var y_min := 30.0
@export var y_max := 620.0
@export var radius := 2.2
@export var color := Color(1, 1, 0.85)

var scroll := 0.0
var time := 0.0


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in particle_count:
		var px := fposmod(rng.randf_range(0.0, view_width) - scroll * parallax, view_width)
		var py := rng.randf_range(y_min, y_max)
		var a := clampf(0.3 + 0.45 * sin(time * 2.2 + float(i) * 1.7), 0.08, 0.75)
		draw_circle(Vector2(px, py), radius, Color(color.r, color.g, color.b, a))
