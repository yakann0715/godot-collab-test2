extends Node2D
## 背景ルート。各層（空/遠雲/近雲/きらめき/森/花畑）へスクロール量と時刻を配る。
## 実素材スロット res://assets/images/fairy_background.png があれば
## Sprite2D を画面いっぱいに表示し、ダミー層を隠す。

@export var image_path := "res://assets/images/fairy_background.png"
@export var view_size := Vector2(1280, 720)

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _layers: Node2D = $Layers


func _ready() -> void:
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null and tex.get_size().x > 0.0 and tex.get_size().y > 0.0:
			_sprite.texture = tex
			_sprite.position = view_size * 0.5
			_sprite.scale = view_size / tex.get_size()
			_sprite.visible = true
			_layers.visible = false


func set_scroll_state(scroll_px_total: float, time: float) -> void:
	for layer in _layers.get_children():
		layer.set("scroll", scroll_px_total)
		layer.set("time", time)
		(layer as CanvasItem).queue_redraw()
