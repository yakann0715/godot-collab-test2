extends Node2D
## ガンナーシーンのルート（原点=足元中央）。
## 実素材 res://assets/images/sniper_gunner.png があれば Sprite2D に
## 差し替え、無ければダミーの図形アート（Art）を表示する。

@export var image_path := "res://assets/images/sniper_gunner.png"
@export var image_height := 280.0
@export var image_recoil_px := 7.0

@onready var _art = $Art
@onready var _image: Sprite2D = $ImageSprite


func _ready() -> void:
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null and tex.get_size().y > 0.0:
			_image.texture = tex
			var s := image_height / tex.get_size().y
			_image.scale = Vector2(s, s)
			_image.position = Vector2(0, -image_height * 0.5)
			_image.visible = true
			_art.visible = false


## 呼吸・髪揺れ・反動・マズルフラッシュの現在値を渡す（毎フレーム）。
func set_anim(sway: float, breath: float, recoil: float, flash: float) -> void:
	if _image.visible:
		_image.position.x = recoil * image_recoil_px
		return
	_art.sway = sway
	_art.breath = breath
	_art.recoil = recoil
	_art.flash = flash
	_art.queue_redraw()
