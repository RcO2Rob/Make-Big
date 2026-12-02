extends Node

const MUSIC = preload("res://sound/audio/quiet-strings.wav")
const BOX_FULL_MUSIC = preload("res://sound/audio/box-full.wav")
const GALAXY_MUSIC = preload("res://sound/audio/galaxy-complete.wav")
const MERGES = [
	preload("res://sound/audio/sugar-snap-1.wav"),
	preload("res://sound/audio/sugar-snap-2.wav"),
	preload("res://sound/audio/sugar-snap-3.wav"),
]
const SCANS = [
	preload("res://sound/audio/picker-tick-1.wav"),
	preload("res://sound/audio/picker-tick-2.wav"),
	preload("res://sound/audio/picker-tick-3.wav"),
]
const BURST = preload("res://sound/audio/box-pop.wav")
const MUSIC_DB = -12.0
const ENDING_DB = -10.0
const MERGE_DB = -7.0
const BURST_DB = -4.0
const SCAN_DB = -4.0
const BURST_DUCK_DB = 6.0

var music: AudioStreamPlayer
var ending: AudioStreamPlayer
var burst: AudioStreamPlayer
var merge_players: Array[AudioStreamPlayer] = []
var scan_players: Array[AudioStreamPlayer] = []
var next_merge := 0
var next_scan := 0
var muted := false
var music_fade: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var loop := MUSIC.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
	music = _player(loop, MUSIC_DB)
	ending = _player(null, ENDING_DB)
	burst = _player(BURST, BURST_DB, 2)
	for sound in MERGES:
		merge_players.append(_player(sound, MERGE_DB, 1))
	for sound in SCANS:
		scan_players.append(_player(sound, SCAN_DB, 1))

func _player(sound: AudioStream, level: float, voices: int = 1) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = sound
	player.volume_db = level
	player.max_polyphony = voices
	add_child(player)
	return player

func start_music() -> void:
	if music.playing:
		return
	music.volume_db = -80.0 if muted else -48.0
	music.play()
	if not muted:
		music_fade = create_tween()
		music_fade.tween_property(music, "volume_db", MUSIC_DB, 0.12)

func stop_music() -> void:
	_stop_music_fade()
	music.stop()
	ending.stop()
	ending.stream = null

func play_ending(cue: AudioStreamWAV) -> void:
	ending.stream = cue
	ending.play()
	_stop_music_fade()
	if muted or not music.playing:
		music.stop()
		return
	music_fade = create_tween()
	music_fade.tween_property(music, "volume_db", -55.0, 0.24)
	music_fade.tween_callback(music.stop)

func play_merge() -> void:
	if muted:
		return
	var player := merge_players[next_merge]
	player.volume_db = MERGE_DB - BURST_DUCK_DB if burst.playing and burst.get_playback_position() < 0.19 else MERGE_DB
	player.play()
	next_merge = (next_merge + 1) % merge_players.size()

func play_burst() -> void:
	if muted:
		return
	burst.play()
	if music.playing:
		_stop_music_fade()
		music.volume_db = minf(music.volume_db, MUSIC_DB - BURST_DUCK_DB)
		music_fade = create_tween()
		music_fade.tween_interval(0.10)
		music_fade.tween_property(music, "volume_db", MUSIC_DB, 0.35)

func play_scan_step(progress: float, locked: bool = false) -> void:
	if muted:
		return
	var player := scan_players[next_scan]
	player.pitch_scale = 0.81 if locked else lerpf(1.08, 0.95, progress)
	player.play()
	next_scan = (next_scan + 1) % scan_players.size()

func stop_scan() -> void:
	for player in scan_players:
		player.stop()

func _stop_music_fade() -> void:
	if music_fade and music_fade.is_valid():
		music_fade.kill()

func toggle_mute() -> void:
	muted = not muted
	_stop_music_fade()
	if ending.stream != null:
		music.stop()
	music.volume_db = -80.0 if muted else MUSIC_DB
	ending.volume_db = -80.0 if muted else ENDING_DB
	burst.volume_db = -80.0 if muted else BURST_DB
	for player in merge_players:
		player.volume_db = -80.0 if muted else MERGE_DB
	for player in scan_players:
		player.volume_db = -80.0 if muted else SCAN_DB
