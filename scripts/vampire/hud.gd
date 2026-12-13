extends CanvasLayer
## 吸血鬼HUD（配置・色・フォントはhud.tscn側）。本体とはsignalとメソッドでやり取り。

signal attack_button_down
signal attack_button_up
signal dash_pressed
signal special_pressed

@export var bar_left: float = 19.0
@export var bar_width: float = 314.0
@export var hp_color: Color = Color(0.85, 0.25, 0.35)
@export var hp_low_color: Color = Color(1, 0.15, 0.2)
@export var gauge_color: Color = Color(0.75, 0.3, 0.95)
@export var gauge_max_color: Color = Color(1, 0.3, 0.45)
@export var banner_hold: float = 1.5
@export var banner_fade: float = 0.6
@export var flash_fade_speed: float = 1.6
@export var help_touch: String = "左スティック:移動　ボタン:攻撃/ダッシュ/必殺"
@export var help_keyboard: String = "WASD/矢印:移動　J/クリック:攻撃　Shift/K:ダッシュ　L:必殺（ゲージ満タン時）"

var _banner_tween: Tween

@onready var _flash: ColorRect = %Flash
@onready var _joy: Node2D = %Joystick
@onready var _hp_fg: ColorRect = %HpFg
@onready var _hp_label: Label = %HpLabel
@onready var _gauge_fg: ColorRect = %GaugeFg
@onready var _gauge_label: Label = %GaugeLabel
@onready var _wave_label: Label = %WaveLabel
@onready var _score_label: Label = %ScoreLabel
@onready var _combo_label: Label = %ComboLabel
@onready var _banner: Label = %Banner
@onready var _state_label: Label = %StateLabel
@onready var _help_label: Label = %HelpLabel
@onready var _special_btn: Button = %SpecialButton


func _ready() -> void:
	%AttackButton.button_down.connect(func() -> void: attack_button_down.emit())
	%AttackButton.button_up.connect(func() -> void: attack_button_up.emit())
	%DashButton.pressed.connect(func() -> void: dash_pressed.emit())
	_special_btn.pressed.connect(func() -> void: special_pressed.emit())


func _process(delta: float) -> void:
	if _flash.color.a > 0.0:
		_flash.color.a = maxf(0.0, _flash.color.a - delta * flash_fade_speed)


func set_values(hp: int, max_hp: int, gauge: float, gauge_max: float, score: int,
		wave: int, wave_total: int, enemies_left: int, combo: int) -> void:
	var frac := clampf(float(hp) / float(max_hp), 0.0, 1.0)
	_hp_fg.offset_right = bar_left + bar_width * frac
	_hp_fg.color = hp_color if frac > 0.3 else hp_low_color
	_hp_label.text = "HP %d" % hp
	var gf := clampf(gauge / gauge_max, 0.0, 1.0)
	_gauge_fg.offset_right = bar_left + bar_width * gf
	_gauge_fg.color = gauge_max_color if gf >= 1.0 else gauge_color
	_gauge_label.text = "必殺ゲージ MAX！" if gf >= 1.0 else "必殺ゲージ %d%%" % int(gf * 100.0)
	_score_label.text = "SCORE %d" % score
	if wave >= 0:
		_wave_label.text = "WAVE %d/%d　残り敵 %d" % [wave + 1, wave_total, enemies_left]
	_combo_label.text = "%d COMBO!" % combo if combo >= 3 else ""
	_state_label.text = "必殺「紅月バースト」使用可能！" if gf >= 1.0 else ""
	_special_btn.modulate.a = 1.0 if gf >= 1.0 else 0.55


func show_banner(text: String, hold: float = -1.0) -> void:
	_banner.text = text
	_banner.modulate.a = 1.0
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(banner_hold if hold < 0.0 else hold)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, banner_fade)


func flash_screen(color: Color) -> void:
	_flash.color = color


func set_help(touch: bool) -> void:
	_help_label.text = help_touch if touch else help_keyboard


func set_joy(active: bool, base: Vector2, knob: Vector2) -> void:
	_joy.active = active
	_joy.base = base
	_joy.knob = knob
	_joy.queue_redraw()
