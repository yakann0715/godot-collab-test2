extends Node2D
## 敵ロボット1体分の状態と見た目（原点=足元中央）。
## 位置・拡大率は親ゲームが奥行き depth から決めて設定する。
## 実素材 res://assets/images/sniper_enemy.png があれば Sprite2D に差し替え、
## ダミーアートはHPバーと被弾フラッシュだけ残す。
## 命中判定の矩形は子ノード HitArea/HitShape（CollisionShape2D）で編集できる。

@export var image_path := "res://assets/images/sniper_enemy.png"
@export var image_height := 195.0
@export var first_shot_delay_min := 1.2
@export var first_shot_delay_max := 2.4
@export var shoot_interval_factor_min := 0.85
@export var shoot_interval_factor_max := 1.2
@export var flash_decay_rate := 5.0

var hp := 1
var max_hp := 1
var speed := 1.0 ## ウェーブの速度係数（個体差込み）
var shoot_interval := 3.0
var lane_offset := 0.0 ## レーンの中心からの横ずれ（px）
var depth := 0.0 ## 0=最奥 0.78=停止位置
var flash := 0.0

var _shoot_t := 0.0

@onready var _art = $Art
@onready var _image: Sprite2D = $ImageSprite
@onready var _hit_shape: CollisionShape2D = $HitArea/HitShape


func _ready() -> void:
	_art.phase = randf() * 6.28
	if ResourceLoader.exists(image_path):
		var tex := load(image_path) as Texture2D
		if tex != null and tex.get_size().y > 0.0:
			_image.texture = tex
			var s := image_height / tex.get_size().y
			_image.scale = Vector2(s, s)
			_image.position = Vector2(0, -image_height * 0.5)
			_image.visible = true
			_art.show_body = false


func setup(p_hp: int, p_speed: float, p_shoot_interval: float, p_lane_offset: float) -> void:
	hp = p_hp
	max_hp = p_hp
	speed = p_speed
	shoot_interval = p_shoot_interval
	lane_offset = p_lane_offset
	depth = 0.0
	flash = 0.0
	_shoot_t = randf_range(first_shot_delay_min, first_shot_delay_max)


## 奥行きを進め、停止後は射撃タイマーを回す。撃つべきフレームで true。
func advance(delta: float, depth_stop: float, depth_rate: float) -> bool:
	if depth < depth_stop:
		depth = minf(depth_stop, depth + speed * depth_rate * delta)
		return false
	_shoot_t -= delta
	if _shoot_t <= 0.0:
		_shoot_t = shoot_interval * randf_range(shoot_interval_factor_min, shoot_interval_factor_max)
		return true
	return false


## ダメージを与え、倒れたら true。
func apply_damage(dmg: int) -> bool:
	hp -= dmg
	flash = 1.0
	return hp <= 0


## 命中判定矩形の中心（このノードの原点からのずれ、拡大率込み）。
func hit_center_offset() -> Vector2:
	return _hit_shape.position * scale


## 命中判定矩形の半分の大きさ（拡大率込み）。
func hit_half_extents() -> Vector2:
	var rect := _hit_shape.shape as RectangleShape2D
	if rect == null:
		return Vector2.ZERO
	return rect.size * 0.5 * scale


## 被弾フラッシュとHPバーの見た目を更新する（毎フレーム）。
func tick_visual(delta: float, time: float) -> void:
	flash = maxf(0.0, flash - delta * flash_decay_rate)
	_art.time = time
	_art.flash = flash
	_art.hp_frac = float(hp) / float(maxi(max_hp, 1))
	_art.queue_redraw()
