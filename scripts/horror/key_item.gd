extends Node3D
## 出口の鍵。見た目は key_item.tscn の子ノード。回転と上下動だけスクリプト。

@export var spin_speed := 1.8
@export var bob_height := 1.0
@export var bob_amplitude := 0.12
@export var bob_speed := 2.5
@export var pickup_distance := 1.5

var _t := 0.0
var _base_y := 0.0  # 配置された高さ（2階に置いても沈まないように）


func _ready() -> void:
	_base_y = position.y


func _process(delta: float) -> void:
	_t += delta
	rotate_y(delta * spin_speed)
	position.y = _base_y + sin(_t * bob_speed) * bob_amplitude
