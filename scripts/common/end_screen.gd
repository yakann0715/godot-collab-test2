extends CanvasLayer
## 結末画面（共通）。見た目は end_screen.tscn の子ノード、文面は main が入れる。

signal retry_pressed
signal menu_pressed

@export var show_menu_button := true

@onready var _bg: ColorRect = $Bg
@onready var _title: Label = $Title
@onready var _body: Label = $Body
@onready var _retry: Button = $RetryButton
@onready var _menu: Button = $MenuButton


func _ready() -> void:
	_retry.pressed.connect(func() -> void: retry_pressed.emit())
	_menu.pressed.connect(func() -> void: menu_pressed.emit())


func setup(clear: bool, title_clear: String, title_over: String,
		body_text: String, with_menu: bool, alpha_clear: float, alpha_over: float) -> void:
	_bg.color = Color(0, 0, 0, alpha_clear) if clear else Color(0.08, 0, 0, alpha_over)
	_title.text = title_clear if clear else title_over
	_title.add_theme_color_override("font_color",
		Color(0.6, 1.0, 0.75) if clear else Color(1.0, 0.35, 0.3))
	_body.text = body_text
	show_menu_button = with_menu
	_menu.visible = with_menu
	if with_menu:
		_retry.position = Vector2(-240, 110)
	else:
		_retry.position = Vector2(-110, 110)
