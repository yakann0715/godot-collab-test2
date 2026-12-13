extends Node2D
## 血の雫シーンのルート。消滅しない（旧仕様）。

var arena_pos := Vector2.ZERO

@onready var _art: Node2D = $Art


func setup(pos: Vector2) -> void:
	arena_pos = pos
	position = pos


func set_time(t: float) -> void:
	_art.t = t
	_art.queue_redraw()
