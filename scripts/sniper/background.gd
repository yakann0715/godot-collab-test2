extends Node2D
## 背景シーンのルート。遠景・地面の2層パララックスをまとめる。
## 実素材 res://assets/images/sniper_background.png があれば
## Sprite2D に差し替え、ダミーの図形アートは隠す。

@export var image_path := "res://assets/images/sniper_background.png"
@export var view_size := Vector2(1280, 720)
@export var far_parallax := 0.4
@export var ground_parallax := 0.18
@export var image_parallax := 0.2
@export var sway_amplitude := 5.0
@export var sway_speed := 0.12

@onready var _far = $Far
@onready var _ground = $Ground
@onready var _image: Sprite2D = $ImageSprite

var _image_base_x := 0.0


func _ready() -> void:
	_image_base_x = view_size.x * 0.5
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null and tex.get_size().x > 0.0 and tex.get_size().y > 0.0:
			_image.texture = tex
			var s := maxf(view_size.x / tex.get_size().x, view_size.y / tex.get_size().y)
			_image.scale = Vector2(s, s)
			_image.position = view_size * 0.5
			_image.visible = true
			_far.visible = false
			_ground.visible = false


## カメラの中心からのずれに応じて各層をずらす（毎フレーム呼ばれる）。
func set_parallax(camera_offset_x: float, time: float) -> void:
	if _image.visible:
		_image.position.x = _image_base_x + camera_offset_x * image_parallax
		return
	_far.position.x = camera_offset_x * far_parallax + sin(time * sway_speed) * sway_amplitude
	_ground.position.x = camera_offset_x * ground_parallax
	_far.time = time
	_ground.time = time
	_far.queue_redraw()
	_ground.queue_redraw()
