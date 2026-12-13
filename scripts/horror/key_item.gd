extends Node3D
## 出口の鍵。見た目は key_item.tscn の子ノード。回転と上下動だけスクリプト。

@export var spin_speed := 1.8
@export var bob_height := 1.0
@export var bob_amplitude := 0.12
@export var bob_speed := 2.5
@export var pickup_distance := 1.5

var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	rotate_y(delta * spin_speed)
	position.y = bob_height + sin(_t * bob_speed) * bob_amplitude
