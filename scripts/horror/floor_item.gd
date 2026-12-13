extends Node3D
## 床に落ちているアイテム。見た目は各アイテムシーンの子ノード（ダミー）。
## 実モデルが model_path に置かれたら読み込んで差し替える（SLOTS.md 参照）。
## アイテム定義（名前・説明・メモ本文）はインスタンス側の @export で調整する。

@export var item_id := "battery"
@export var display_name := "乾電池"
@export_multiline var description := ""
## 謎のメモ用。本文は horror_world.tscn の各インスタンスで編集できる。
@export var memo_title := ""
@export_multiline var memo_body := ""
@export var pickup_distance := 1.6
@export var spin_speed := 1.4
@export var bob_height := 0.35
@export var bob_amplitude := 0.06
@export var bob_speed := 2.2
@export var model_path := ""
@export var icon_path := ""
@export var model_scale := 1.0

var _t := 0.0
var _base_y := 0.0  # 配置された高さ（2階のアイテムでも沈まないように）

@onready var _visual: Node3D = $Visual


func _ready() -> void:
	_base_y = position.y
	if not model_path.is_empty() and ResourceLoader.exists(model_path):
		var model := (load(model_path) as PackedScene).instantiate() as Node3D
		model.scale = Vector3.ONE * model_scale
		add_child(model)
		_visual.visible = false


func _process(delta: float) -> void:
	_t += delta
	rotate_y(delta * spin_speed)
	position.y = _base_y + sin(_t * bob_speed) * bob_amplitude
