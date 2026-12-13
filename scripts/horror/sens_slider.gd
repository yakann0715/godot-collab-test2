extends Control
## 視点の速さスライダ（タッチでもドラッグできる専用実装）。

signal value_changed(value: float)

@export var min_value := 0.5
@export var max_value := 2.0
@export var value := 1.0
@export var pad := 16.0

var _dragging := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_dragging = true
			_set_from_x(event.position.x)
		else:
			_dragging = false
	elif event is InputEventScreenDrag and _dragging:
		_set_from_x(event.position.x)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.pressed:
			_set_from_x(event.position.x)
	elif event is InputEventMouseMotion and _dragging:
		_set_from_x(event.position.x)


func _set_from_x(x: float) -> void:
	var ratio := clampf((x - pad) / maxf(size.x - pad * 2.0, 1.0), 0.0, 1.0)
	var v := snappedf(min_value + ratio * (max_value - min_value), 0.1)
	if not is_equal_approx(v, value):
		value = v
		value_changed.emit(v)
		queue_redraw()


func _draw() -> void:
	var y := size.y * 0.5
	var ratio := (value - min_value) / (max_value - min_value)
	var kx := pad + ratio * (size.x - pad * 2.0)
	draw_line(Vector2(pad, y), Vector2(size.x - pad, y), Color(1, 1, 1, 0.25), 6.0)
	draw_line(Vector2(pad, y), Vector2(kx, y), Color(0.55, 0.75, 1.0, 0.9), 6.0)
	draw_circle(Vector2(kx, y), 14.0, Color(0.9, 0.93, 1.0))
