extends Node
class_name MusicManager

enum GearSFX {Grinding, Explode, Move, HalfDamage, DoubleDamage, IgnoreDamage, PierceDamage}

@onready var loop_start: AudioStreamPlayer = $LoopStart
@onready var loop_start_overlap: AudioStreamPlayer = $LoopStart_overlap
@onready var loop_midgame: AudioStreamPlayer = $LoopMidgame
@onready var loop_midgame_overlap: AudioStreamPlayer = $LoopMidgame_overlap
@onready var battle_start: AudioStreamPlayer = $BattleStart
@onready var win: AudioStreamPlayer = $Win
@onready var loss: AudioStreamPlayer = $Loss
@onready var loop_menu: AudioStreamPlayer = $LoopMenu
@onready var sfx_prang_random: AudioStreamPlayer = $sfx_prang_random
@onready var sfx_gear_grinding_1: AudioStreamPlayer = $sfx_GearGrinding_1
@onready var sfx_gear_move: AudioStreamPlayer = $sfx_GearMove
@onready var sfx_gear_explosion: AudioStreamPlayer = $sfx_GearExplosion
@onready var sfx_half_damage: AudioStreamPlayer = $sfx_HalfDamage
@onready var sfx_double_damage: AudioStreamPlayer = $sfx_DoubleDamage
@onready var sfx_ignore_damage: AudioStreamPlayer = $sfx_IgnoreDamage
@onready var sfx_pierce_damage: AudioStreamPlayer = $sfx_PierceDamage


# Verse/Bridge (Scores A-B, E-F): 25s:260ms
# Chorus (Score C-D, G-H) 27s:790ms
# I have my DAW clock set at 95 BPM.  Please note that this may differ.  I can alter the format if necessary
#
# Scores will have reverb, which programatically may be a little hard to work with, but the end result once timed
# as expected is a WAV loop in which sections flow together with that little bit of overlap reverb so it all feels and sounds organic.
#
# Intro and Outro (Scores I-K) remain, as well as any requests to be fulfilled
# Current composition:
# BATTLE START: Score X
# Immediate progression into A-D on a loop
# Near-Win/Loss transitions to E-H on a loop
# Win finishes loop with J, Loss with K

@export var loop_pos:float = 52.52
@export var is_main_menu:bool = false
var is_start_loop:bool = true
var is_midgame_loop:bool = false
var is_fade_in:bool = false
var is_fade_out:bool = false

func _ready() -> void:
	SignalBus.music_manager = self
	if is_main_menu:
		loop_menu.play()

func _process(_delta: float) -> void:
	if is_main_menu:
		return
	if is_fade_in or is_fade_out:
		return
	if is_start_loop:
		play_loop()
	elif is_midgame_loop:
		play_midgame_loop()

func _fade_out_stream(target_stream:AudioStreamPlayer, fade_out_delay:float=1.0) -> void:
	is_fade_out = true
	var tween:Tween = get_tree().create_tween()
	tween.tween_method(_set_stream_volume.bind(target_stream), target_stream.volume_linear, 0.0, fade_out_delay)
	tween.tween_callback(_fadeout_done.bind(target_stream))

func _fade_in_stream(target_stream:AudioStreamPlayer, fade_in_delay:float=1.0) -> void:
	is_fade_in = true
	var tween:Tween = get_tree().create_tween()
	tween.tween_method(_set_stream_volume.bind(target_stream), 0.0, 1.0, fade_in_delay)
	tween.tween_callback(_fadein_done)

func _set_stream_volume(volume:float, target_stream:AudioStreamPlayer) -> void:
	target_stream.volume_linear = volume

func _fadeout_done(stop_stream:AudioStreamPlayer) -> void:
	is_fade_out = false
	stop_stream.stop()

func _fadein_done() -> void:
	is_fade_in = false

func play_loop() -> void:
	loop_exchange(loop_start, loop_start_overlap, loop_pos)

func play_midgame_loop() -> void:
	if not is_midgame_loop:
		is_midgame_loop = true
		is_start_loop = false
	if loop_start.playing or loop_start_overlap.playing:
		# fade out loop start
		# fade in at offset
		var current:AudioStreamPlayer = loop_start if loop_start.playing else loop_start_overlap
		#_fade_out_stream(current)
		var pos:float = current.get_playback_position()
		current.stop()
		print("midgame transition")
		loop_midgame.play(pos)
		_fade_in_stream(loop_midgame)
	else:
		loop_exchange(loop_midgame, loop_midgame_overlap, loop_pos)

func loop_exchange(primary_player:AudioStreamPlayer, overlap_player:AudioStreamPlayer, transition_position:float) -> void:
	if primary_player.playing and not primary_player.stream_paused:
		if primary_player.get_playback_position() > transition_position:
			# fade out loop start
			_fade_out_stream(primary_player)
			overlap_player.play()
			_fade_in_stream(overlap_player)
	elif overlap_player.playing and not overlap_player.stream_paused:
		if overlap_player.get_playback_position() > transition_position:
			# fade out loop start overlap
			_fade_out_stream(overlap_player)
			primary_player.play()
			_fade_in_stream(primary_player)
	elif not primary_player.stream_paused and not overlap_player.stream_paused:
		primary_player.play()
		_fade_in_stream(primary_player)

func play_battle_start() -> void:
	battle_start.play()

func play_win() -> void:
	endgame_loop_volume_lower()
	win.play()

func play_loss() -> void:
	endgame_loop_volume_lower()
	loss.play()

func endgame_loop_volume_lower() -> void:
	var current:AudioStreamPlayer = loop_midgame if loop_midgame.playing else loop_midgame_overlap
	current.stream_paused = true
	await get_tree().create_timer(3).timeout
	current.stream_paused = false
	_fade_in_stream(current)

func play_click() -> void:
	sfx_prang_random.play()

func play_gear_effect(sfx_type:GearSFX) -> void:
	match  sfx_type:
		GearSFX.Grinding:
			sfx_gear_grinding_1.play()
		GearSFX.Explode:
			sfx_gear_explosion.play()
		GearSFX.Move:
			sfx_gear_move.play()
		GearSFX.HalfDamage:
			pass
			#sfx_half_damage.play()
		GearSFX.DoubleDamage:
			pass
			#sfx_double_damage.play()
		GearSFX.IgnoreDamage:
			pass
			#sfx_ignore_damage.play()
		GearSFX.PierceDamage:
			pass
			#sfx_pierce_damage.play()
