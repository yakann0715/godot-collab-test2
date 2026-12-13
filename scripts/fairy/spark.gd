extends Node2D
## スパーク/軌跡1個。寿命が尽きたらゲーム本体が取り除く。

@export var lifetime := 0.35
@export var drift_factor := 0.5 ## スクロール速度に対する左流れの割合

var _remaining := 0.35

@onready var _art: Node2D = $Art


func setup(spawn_position: Vector2, size_scale: float, color: Color) -> void:
	position = spawn_position
	_remaining = lifetime
	_art.set("size_scale", size_scale)
	_art.set("color", color)
	_art.set("life", 1.0)


## 戻り値 false なら寿命切れ。
func step(delta: float, scroll_px: float) -> bool:
	_remaining -= delta
	position.x -= scroll_px * drift_factor * delta
	_art.set("life", clampf(_remaining / lifetime, 0.0, 1.0))
	_art.queue_redraw()
	return _remaining > 0.0
