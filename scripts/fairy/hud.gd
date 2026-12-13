extends CanvasLayer
## 妖精ミニゲームの HUD。配置・色・フォントは hud.tscn に保存される。
## バリアボタンは barrier_pressed シグナルでゲーム本体へ知らせる。

signal barrier_pressed

@export var progress_left := -258.0 ## 進行バー前景の左端オフセット（中心基準）
@export var progress_width := 516.0
@export var banner_hold_time := 1.5
@export var banner_fade_time := 0.6
@export var flash_decay := 1.5 ## 被弾フラッシュの薄れ速度（/秒）

var _banner_tween: Tween

@onready var _flash: ColorRect = $Root/Flash
@onready var _hearts: Node2D = $Hearts
@onready var _dist_label: Label = $Root/DistLabel
@onready var _progress_fg: ColorRect = $Root/ProgressFg
@onready var _score_label: Label = $Root/ScoreLabel
@onready var _combo_label: Label = $Root/ComboLabel
@onready var _banner: Label = $Root/Banner
@onready var _state_label: Label = $Root/StateLabel
@onready var _help_label: Label = $Root/HelpLabel
@onready var _barrier_button: Button = $Root/BarrierButton


func _ready() -> void:
	_barrier_button.pressed.connect(func() -> void: barrier_pressed.emit())


func set_touch_mode(touch: bool) -> void:
	_help_label.text = "ドラッグ:移動　バリアボタン:まもりの羽根" if touch \
		else "WASD/矢印 or ドラッグ:移動　Space:まもりの羽根（無敵バリア）"


func set_hearts(count: int) -> void:
	_hearts.set("count", count)
	_hearts.queue_redraw()


func set_score(score: int) -> void:
	_score_label.text = "SCORE %d" % score


func set_distance(dist: float, goal: float) -> void:
	_dist_label.text = "きょり %dm / %dm" % [int(dist), int(goal)]
	var frac := clampf(dist / goal, 0.0, 1.0)
	_progress_fg.set_anchor_and_offset(SIDE_RIGHT, 0.5, progress_left + progress_width * frac, true)


func set_combo(combo: int) -> void:
	_combo_label.text = "コンボ ×%d" % combo if combo >= 2 else ""


func set_state_text(text: String) -> void:
	_state_label.text = text


## バナー表示。旧コードは新しいバナーを出しても古い Tween が残り、
## 後から古い Tween が新しいバナーを消してしまう競合があったため、
## 表示のたびに前の Tween を止める。
func show_banner(text: String) -> void:
	_banner.text = text
	_banner.modulate.a = 1.0
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(banner_hold_time)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, banner_fade_time)


func flash_damage() -> void:
	_flash.color.a = 0.4


func update_flash(delta: float) -> void:
	if _flash.color.a > 0.0:
		_flash.color.a = maxf(0.0, _flash.color.a - delta * flash_decay)
