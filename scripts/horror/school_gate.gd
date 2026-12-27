extends Node3D
## 学校の正門。見た目は school_gate.tscn の子ノード（ダミー）。
## 現段階では固く閉ざされていて開かない。後で開くイベントを足せるよう、
## 開錠は set_open() に集約してある（今はどこからも呼ばれない）。

@export var interact_distance := 3.2
@export_multiline var locked_message := "正門は固く閉ざされている。鍵穴も、開く気配もない。"

var is_open := false

@onready var _lamp: OmniLight3D = $GateLight
@onready var _label: Label3D = $GateLabel


func set_open() -> void:
	is_open = true
	_lamp.light_color = Color(0.3, 1.0, 0.55)
	_label.modulate = Color(0.45, 1.0, 0.65)
