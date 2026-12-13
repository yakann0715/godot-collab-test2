extends Node3D
## 出口ドア。見た目は exit_door.tscn の子ノード。鍵取得で赤→緑に変わる。

@export var clear_distance := 1.3

@onready var _door: MeshInstance3D = $Door
@onready var _light: OmniLight3D = $ExitLight
@onready var _label: Label3D = $ExitLabel


func set_open() -> void:
	var mat := _door.material_override as StandardMaterial3D
	if mat != null:
		mat = mat.duplicate()
		mat.albedo_color = Color(0.05, 0.14, 0.08)
		mat.emission = Color(0.25, 1.0, 0.5)
		mat.emission_energy_multiplier = 2.0
		_door.material_override = mat
	_light.light_color = Color(0.3, 1.0, 0.55)
	_label.modulate = Color(0.45, 1.0, 0.65)
