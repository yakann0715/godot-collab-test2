extends Node2D
## 背景シーンのルート。子パーツ（空/月/洋館/柵/床/アリーナ枠/蝋燭）へ時刻を配る。
## 実背景画像があればダミーパーツの代わりに表示する。

@export var image_path: String = "res://assets/images/vampire_background.png"
@export var image_size: Vector2 = Vector2(1280, 720)

@onready var _parts: Node2D = $Parts
@onready var _image: Sprite2D = $ImageSlot


func _ready() -> void:
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null:
			_image.texture = tex
			_image.position = image_size * 0.5
			_image.scale = Vector2(image_size.x / tex.get_width(), image_size.y / tex.get_height())
			_image.visible = true
			_parts.visible = false


func set_time(t: float) -> void:
	for part in _parts.get_children():
		part.t = t
		part.queue_redraw()
