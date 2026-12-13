extends Node2D
## スパーク1個分。一定時間で消える。

@export var duration := 0.3

var _t := 0.0

@onready var _art = $Art


func setup(big: float, color: Color) -> void:
	_t = duration
	# _ready 前に呼ばれることがあるため、Art は直接引く
	var art = get_node_or_null("Art")
	if art != null:
		art.big = big
		art.color = color
		art.life = 1.0
		art.queue_redraw()


## 消滅したら true。
func advance(delta: float) -> bool:
	_t -= delta
	_art.life = clampf(_t / duration, 0.0, 1.0)
	_art.queue_redraw()
	return _t <= 0.0
