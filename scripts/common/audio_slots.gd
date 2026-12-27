extends Node
## 音声スロット（オートロード AudioSlots）。
## 決まったパスに実ファイルが置かれたら読み込んで鳴らす。無ければ無音で正常動作する。
## スロット一覧とタイミングは docs/project/SLOTS.md が正。

@export var bgm_volume_db := -6.0
@export var se_volume_db := -3.0
@export var se_pool_size := 8

const BGM_PATHS := {
	"bgm_menu": "res://assets/audio/bgm/bgm_menu.ogg",
	"bgm_horror": "res://assets/audio/bgm/bgm_horror.ogg",
	"bgm_sniper": "res://assets/audio/bgm/bgm_sniper.ogg",
	"bgm_fairy": "res://assets/audio/bgm/bgm_fairy.ogg",
	"bgm_vampire": "res://assets/audio/bgm/bgm_vampire.ogg",
}
const SE_PATHS := {
	"ui_confirm": "res://assets/audio/se/ui_confirm.wav",
	"horror_key": "res://assets/audio/se/horror_key.wav",
	"horror_pickup": "res://assets/audio/se/horror_pickup.wav",
	"horror_item_use": "res://assets/audio/se/horror_item_use.wav",
	"horror_talk": "res://assets/audio/se/horror_talk.wav",
	"horror_caught": "res://assets/audio/se/horror_caught.wav",
	"horror_clear": "res://assets/audio/se/horror_clear.wav",
	"sniper_shot": "res://assets/audio/se/sniper_shot.wav",
	"sniper_reload": "res://assets/audio/se/sniper_reload.wav",
	"sniper_hit": "res://assets/audio/se/sniper_hit.wav",
	"sniper_hurt": "res://assets/audio/se/sniper_hurt.wav",
	"sniper_wave_clear": "res://assets/audio/se/sniper_wave_clear.wav",
	"fairy_item": "res://assets/audio/se/fairy_item.wav",
	"fairy_hurt": "res://assets/audio/se/fairy_hurt.wav",
	"fairy_barrier": "res://assets/audio/se/fairy_barrier.wav",
	"fairy_goal": "res://assets/audio/se/fairy_goal.wav",
	"vampire_slash": "res://assets/audio/se/vampire_slash.wav",
	"vampire_hit": "res://assets/audio/se/vampire_hit.wav",
	"vampire_hurt": "res://assets/audio/se/vampire_hurt.wav",
	"vampire_burst": "res://assets/audio/se/vampire_burst.wav",
	"vampire_blood": "res://assets/audio/se/vampire_blood.wav",
}
const LOOP_SE_PATHS := {
	"horror_heartbeat": "res://assets/audio/se/horror_heartbeat.ogg",
}

var _bgm_player: AudioStreamPlayer
var _se_players: Array[AudioStreamPlayer] = []
var _loop_players := {}
var _current_bgm := ""


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = bgm_volume_db
	add_child(_bgm_player)
	for i in se_pool_size:
		var p := AudioStreamPlayer.new()
		p.volume_db = se_volume_db
		add_child(p)
		_se_players.append(p)


func _load_stream(path: String) -> AudioStream:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as AudioStream


func play_bgm(slot: String) -> void:
	if slot == _current_bgm and _bgm_player.playing:
		return
	_current_bgm = slot
	var stream := _load_stream(str(BGM_PATHS.get(slot, "")))
	if stream == null:
		_bgm_player.stop()
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	_bgm_player.stream = stream
	_bgm_player.volume_db = bgm_volume_db
	_bgm_player.play()


func stop_bgm() -> void:
	_current_bgm = ""
	_bgm_player.stop()


func play_se(slot: String) -> void:
	var stream := _load_stream(str(SE_PATHS.get(slot, "")))
	if stream == null:
		return
	for p in _se_players:
		if not p.playing:
			p.stream = stream
			p.volume_db = se_volume_db
			p.play()
			return


## ループSE（心臓音など）。volume_db は呼び出し側が近さで変える。
func play_loop_se(slot: String, volume_db: float) -> void:
	var p: AudioStreamPlayer = _loop_players.get(slot)
	if p == null:
		var stream := _load_stream(str(LOOP_SE_PATHS.get(slot, "")))
		if stream == null:
			return
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		p = AudioStreamPlayer.new()
		p.stream = stream
		add_child(p)
		_loop_players[slot] = p
	p.volume_db = volume_db
	if not p.playing:
		p.play()


func stop_loop_se(slot: String) -> void:
	var p: AudioStreamPlayer = _loop_players.get(slot)
	if p != null:
		p.stop()
