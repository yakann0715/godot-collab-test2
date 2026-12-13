extends Node2D
## 吸血鬼少女シーンのルート（原点=足元中央）。描画は子Art、実画像があれば差し替え。

@export var image_path: String = "res://assets/images/vampire_heroine.png"
@export var image_height: float = 118.0 ## 実画像を表示する高さ(px)
@export var image_offset: Vector2 = Vector2(0, -59)

var walk := 0.0

@onready var _art: Node2D = $Art
@onready var _image: Sprite2D = $ImageSlot


func _ready() -> void:
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null:
			_image.texture = tex
			_image.position = image_offset
			var s := image_height / tex.get_height()
			_image.scale = Vector2(s, s)
			_image.visible = true
			_art.visible = false


func set_visual(t: float, walk_phase: float, atk: float) -> void:
	_art.t = t
	_art.walk = walk_phase
	_art.atk = atk
	_art.queue_redraw()
