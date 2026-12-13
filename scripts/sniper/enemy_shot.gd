extends Node2D
## 敵弾1発分。発射位置から目標位置へ、少し弧を描いて飛ぶ。
## 着弾判定は親ゲームが行う。

@export var arc_height := 26.0

var from_pos := Vector2.ZERO
var to_pos := Vector2.ZERO
var duration := 1.0

var _t := 0.0


func setup(p_from: Vector2, p_to: Vector2, p_duration: float) -> void:
	from_pos = p_from
	to_pos = p_to
	duration = maxf(p_duration, 0.01)
	_t = 0.0
	position = from_pos


## 飛行を進める。着弾したら true。
func advance(delta: float) -> bool:
	_t += delta / duration
	var f := clampf(_t, 0.0, 1.0)
	position = from_pos.lerp(to_pos, f)
	position.y -= sin(f * PI) * arc_height
	return _t >= 1.0
