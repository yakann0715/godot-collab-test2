extends Control
## フローティングスティックの見た目と値。タッチ振り分けは horror_world が一元管理。

@export var max_offset := 52.0
@export var base_radius := 74.0
@export var knob_radius := 30.0

var value := Vector2.ZERO
var _active := false
var _base := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _home() -> Vector2:
	return Vector2(104.0, size.y - 104.0)


func _draw() -> void:
	var center := _base if _active else _home()
	draw_circle(center, base_radius, Color(1, 1, 1, 0.10 if _active else 0.06))
	draw_arc(center, base_radius, 0.0, TAU, 48, Color(1, 1, 1, 0.30 if _active else 0.18), 2.0)
	draw_circle(center + value * max_offset, knob_radius, Color(1, 1, 1, 0.28 if _active else 0.16))


func press_at(local_pos: Vector2) -> void:
	_active = true
	_base = Vector2(
		clampf(local_pos.x, 78.0, maxf(size.x - 78.0, 78.0)),
		clampf(local_pos.y, 78.0, maxf(size.y - 78.0, 78.0)))
	drag_to(local_pos)


func drag_to(local_pos: Vector2) -> void:
	if not _active:
		return
	var diff := local_pos - _base
	if diff.length() > max_offset:
		diff = diff.normalized() * max_offset
	value = diff / max_offset
	queue_redraw()


func release_touch() -> void:
	_active = false
	value = Vector2.ZERO
	queue_redraw()
