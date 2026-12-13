extends StaticBody3D
## 壁1マス。形は wall_block.tscn、色だけ @export で差し替えられる。

@export var tint := Color(0.16, 0.17, 0.21):
	set(value):
		tint = value
		_apply()


func _ready() -> void:
	_apply()


func _apply() -> void:
	var mesh := get_node_or_null("Mesh") as MeshInstance3D
	if mesh == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 1.0
	mesh.material_override = mat
