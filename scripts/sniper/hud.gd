extends CanvasLayer
## スナイパーのHUD。表示の更新とボタン入力の通知だけを担当し、
## ゲームのルールは親（sniper_game.gd）が持つ。
## 配置・色・フォントは hud.tscn 側のノードで編集できる。

signal move_left_changed(pressed: bool)
signal move_right_changed(pressed: bool)
signal aim_pressed
signal shoot_pressed
signal reload_pressed

@export var hp_bar_left := 19.0
@export var hp_bar_width := 314.0
@export_range(0.0, 1.0) var hp_low_threshold := 0.3
@export var hp_ok_color := Color(0.35, 0.9, 0.5)
@export var hp_low_color := Color(0.95, 0.35, 0.3)
@export var damage_flash_alpha := 0.38
@export var damage_flash_decay := 1.4
@export var banner_hold_time := 1.6
@export var banner_fade_time := 0.6
@export var help_text_mouse := "A/D:移動　右クリック長押し or Space:照準　クリック:射撃　R:リロード　照準中はマウスで狙う"
@export var help_text_touch := "タッチ/ドラッグで照準移動・ボタンで操作"

@onready var _damage_flash: ColorRect = $BackRoot/DamageFlash
@onready var _scope_parts: Array = [
	$BackRoot/ScopeTop, $BackRoot/ScopeBottom, $BackRoot/ScopeLeft, $BackRoot/ScopeRight]
@onready var _scope_ring = $ScopeRing
@onready var _rifle_view = $RifleView
@onready var _crosshair: Label = $FrontRoot/Crosshair
@onready var _hp_fg: ColorRect = $FrontRoot/HpFg
@onready var _hp_label: Label = $FrontRoot/HpLabel
@onready var _wave_label: Label = $FrontRoot/WaveLabel
@onready var _score_label: Label = $FrontRoot/ScoreLabel
@onready var _ammo_label: Label = $FrontRoot/AmmoLabel
@onready var _banner: Label = $FrontRoot/Banner
@onready var _state_label: Label = $FrontRoot/StateLabel
@onready var _help_label: Label = $FrontRoot/HelpLabel
@onready var _aim_button: Button = $FrontRoot/AimButton
@onready var _buttons: Array = [
	$FrontRoot/LeftButton, $FrontRoot/RightButton, $FrontRoot/AimButton,
	$FrontRoot/ShootButton, $FrontRoot/ReloadButton]

var _banner_tween: Tween


func _ready() -> void:
	($FrontRoot/LeftButton as Button).button_down.connect(
		func() -> void: move_left_changed.emit(true))
	($FrontRoot/LeftButton as Button).button_up.connect(
		func() -> void: move_left_changed.emit(false))
	($FrontRoot/RightButton as Button).button_down.connect(
		func() -> void: move_right_changed.emit(true))
	($FrontRoot/RightButton as Button).button_up.connect(
		func() -> void: move_right_changed.emit(false))
	_aim_button.pressed.connect(func() -> void: aim_pressed.emit())
	($FrontRoot/ShootButton as Button).pressed.connect(
		func() -> void: shoot_pressed.emit())
	($FrontRoot/ReloadButton as Button).pressed.connect(
		func() -> void: reload_pressed.emit())


func set_hp(hp: int, max_hp: int) -> void:
	var frac := clampf(float(hp) / float(maxi(max_hp, 1)), 0.0, 1.0)
	_hp_fg.offset_right = hp_bar_left + hp_bar_width * frac
	_hp_fg.color = hp_ok_color if frac > hp_low_threshold else hp_low_color
	_hp_label.text = "HP %d" % maxi(hp, 0)


func set_score(score: int) -> void:
	_score_label.text = "SCORE %d" % score


func set_ammo(ammo: int, mag: int) -> void:
	_ammo_label.text = "弾 %d/%d" % [ammo, mag]


func set_wave(wave_index: int, wave_total: int, remaining: int) -> void:
	if wave_index >= 0:
		_wave_label.text = "WAVE %d/%d　残り敵 %d" % [wave_index + 1, wave_total, remaining]


func set_reloading(reloading: bool) -> void:
	_state_label.text = "リロード中……" if reloading else ""


func set_help_touch(touch: bool) -> void:
	_help_label.text = help_text_touch if touch else help_text_mouse


func show_banner(text: String) -> void:
	_banner.text = text
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner.modulate.a = 1.0
	_banner_tween = create_tween()
	_banner_tween.tween_interval(banner_hold_time)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, banner_fade_time)


func set_aiming(on: bool) -> void:
	_crosshair.visible = on
	_scope_ring.visible = on
	_rifle_view.visible = on
	for r in _scope_parts:
		(r as ColorRect).visible = on
	_aim_button.text = "照準解除" if on else "照準"


## クロスヘアの画面座標にスコープ表示を合わせる（毎フレーム）。
func set_scope_center(screen_pos: Vector2, viewport_size: Vector2) -> void:
	_crosshair.position = Vector2(-30, -36) + screen_pos - viewport_size * 0.5
	_scope_ring.center = screen_pos
	if _scope_ring.visible:
		_scope_ring.queue_redraw()


func set_rifle_recoil(recoil: float) -> void:
	_rifle_view.recoil = recoil
	if _rifle_view.visible:
		_rifle_view.queue_redraw()


func damage_flash() -> void:
	_damage_flash.color.a = damage_flash_alpha


func tick_damage_flash(delta: float) -> void:
	if _damage_flash.color.a > 0.0:
		_damage_flash.color.a = maxf(0.0, _damage_flash.color.a - delta * damage_flash_decay)


## 画面座標がHUDボタンの上にあるか（ボタン上のクリックで射撃しないため）。
func is_point_on_button(screen_pos: Vector2) -> bool:
	for b in _buttons:
		var btn := b as Button
		if btn.visible and btn.get_global_rect().has_point(screen_pos):
			return true
	return false
