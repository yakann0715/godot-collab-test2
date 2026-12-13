extends Node2D
## 敵シーン共通ルート（狩人/幽霊/聖騎士は各.tscnでステータスと見た目を設定）。
## 原点=足元中央。描画は子Art、実画像があれば差し替え。進行方向で反転しない（旧仕様）。

@export_enum("狩人", "幽霊", "聖騎士") var kind: int = 0
@export var max_hp: int = 2
@export var base_speed: float = 96.0
@export var dmg: int = 8 ## 接触攻撃ダメージ
@export var radius: float = 30.0 ## 判定半径
@export var image_path: String = "res://assets/images/vampire_enemy_hunter.png"
@export var image_height: float = 98.0
@export var image_offset: Vector2 = Vector2(0, -49)

var arena_pos := Vector2.ZERO
var hp := 1
var speed := 0.0
var atk_cd := 0.5
var flash := 0.0
var kb := Vector2.ZERO
var phase := 0.0

@onready var _art: Node2D = $Art
@onready var _image: Sprite2D = $ImageSlot


func _ready() -> void:
	hp = max_hp
	phase = randf() * 6.28
	_art.kind = kind
	_art.phase = phase
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null:
			_image.texture = tex
			_image.position = image_offset
			var s := image_height / tex.get_height()
			_image.scale = Vector2(s, s)
			_image.visible = true
			_art.visible = false


func setup(pos: Vector2, speed_factor: float, first_attack_cd: float) -> void:
	arena_pos = pos
	position = pos
	hp = max_hp
	speed = base_speed * speed_factor
	atk_cd = first_attack_cd


func set_visual(t: float) -> void:
	_art.t = t
	_art.flash = flash
	_art.hp_frac = float(hp) / float(max_hp)
	_art.queue_redraw()
