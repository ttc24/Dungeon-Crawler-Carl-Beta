extends Node
class_name EnhancedAudio

## Enhanced audio system for Dungeon Crawler Carl - Solo Journey Edition
## Dynamic music, atmospheric sounds, voice acting, and audio events focused on Carl's experience

signal music_track_changed(new_track: String, reason: String)
signal audio_mood_changed(old_mood: String, new_mood: String)
signal voice_line_played(character: String, line_id: String)

enum AudioMood {
	SAFE,           # Safe rooms, peaceful moments
	EXPLORATION,    # Normal dungeon exploration
	TENSION,        # Dangerous situations, combat
	BOSS_FIGHT,     # Boss encounters
	DRAMATIC,       # Story moments, AI interactions
	HORROR,         # Dark moments, disturbing content
	VICTORY,        # Success, achievements
	DESPAIR         # Game over, tragic moments
}

const MUSIC_TRACKS := {
	AudioMood.SAFE: [
		{"file": "safe_room_ambient.ogg", "loop": true, "volume": -10},
		{"file": "peaceful_respite.ogg", "loop": true, "volume": -8}
	],
	AudioMood.EXPLORATION: [
		{"file": "dungeon_exploration_1.ogg", "loop": true, "volume": -12},
		{"file": "dungeon_exploration_2.ogg", "loop": true, "volume": -12},
		{"file": "dungeon_exploration_3.ogg", "loop": true, "volume": -12}
	],
	AudioMood.TENSION: [
		{"file": "building_tension.ogg", "loop": true, "volume": -8},
		{"file": "danger_approaches.ogg", "loop": true, "volume": -6}
	],
	AudioMood.BOSS_FIGHT: [
		{"file": "boss_battle_epic.ogg", "loop": true, "volume": -5},
		{"file": "final_confrontation.ogg", "loop": true, "volume": -3}
	],
	AudioMood.DRAMATIC: [
		{"file": "story_moment.ogg", "loop": false, "volume": -8},
		{"file": "ai_revelation.ogg", "loop": false, "volume": -6}
	],
	AudioMood.HORROR: [
		{"file": "cosmic_horror.ogg", "loop": true, "volume": -10},
		{"file": "existential_dread.ogg", "loop": true, "volume": -8}
	],
	AudioMood.VICTORY: [
		{"file": "triumph.ogg", "loop": false, "volume": -5},
		{"file": "achievement_unlocked.ogg", "loop": false, "volume": -3}
	],
	AudioMood.DESPAIR: [
		{"file": "game_over.ogg", "loop": false, "volume": -8},
		{"file": "tragic_end.ogg", "loop": false, "volume": -6}
	]
}

const AMBIENT_SOUNDS := {
	"dungeon_general": {
		"sounds": ["dripping.ogg", "distant_echoes.ogg", "stone_creaking.ogg"],
		"volume": -18,
		"random_delay": [5.0, 15.0]
	},
	"water_level": {
		"sounds": ["water_lapping.ogg", "underwater_bubbles.ogg", "splash_distant.ogg"],
		"volume": -15,
		"random_delay": [3.0, 10.0]
	},
	"boss_room": {
		"sounds": ["heavy_breathing.ogg", "ominous_rumble.ogg", "energy_charging.ogg"],
		"volume": -12,
		"random_delay": [8.0, 20.0]
	},
	"safe_room": {
		"sounds": ["gentle_hum.ogg", "air_circulation.ogg", "soft_beeping.ogg"],
		"volume": -20,
		"random_delay": [10.0, 30.0]
	}
}

const VOICE_LINES := {
	"carl": {
		"combat_start": [
			"combat/carl_combat_start_1.ogg",
			"combat/carl_combat_start_2.ogg",
			"combat/carl_combat_start_3.ogg"
		],
		"level_up": [
			"progression/carl_level_up_1.ogg",
			"progression/carl_level_up_2.ogg"
		],
		"low_health": [
			"status/carl_low_health_1.ogg",
			"status/carl_low_health_2.ogg"
		],
		"item_found": [
			"items/carl_item_found_1.ogg",
			"items/carl_item_found_2.ogg"
		],
		"boss_encounter": [
			"bosses/carl_boss_encounter_1.ogg",
			"bosses/carl_boss_encounter_2.ogg"
		],
		"story_reactions": [
			"story/carl_ai_first_contact.ogg",
			"story/carl_resistance_meeting.ogg",
			"story/carl_sponsor_offer.ogg"
		],
		"isolation": [
			"emotions/carl_alone_1.ogg",
			"emotions/carl_alone_2.ogg",
			"emotions/carl_determination.ogg"
		],
		"humanity": [
			"emotions/carl_humanity_1.ogg",
			"emotions/carl_hope.ogg",
			"emotions/carl_defiance.ogg"
		]
	},
	"ai_overlords": {
		"mordecai": [
			"ai/mordecai_approval.ogg",
			"ai/mordecai_analysis.ogg",
			"ai/mordecai_disapproval.ogg"
		],
		"zev": [
			"ai/zev_chaos_laugh.ogg",
			"ai/zev_excitement.ogg",
			"ai/zev_bored.ogg"
		],
		"beatrice": [
			"ai/beatrice_elegant.ogg",
			"ai/beatrice_suffering.ogg",
			"ai/beatrice_disdain.ogg"
		]
	},
	"narrator": {
		"floor_introduction": [
			"narrator/floor_intro_1.ogg",
			"narrator/floor_intro_6.ogg",
			"narrator/floor_intro_12.ogg",
			"narrator/floor_intro_18.ogg"
		],
		"story_beats": [
			"narrator/earth_destruction.ogg",
			"narrator/crawl_introduction.ogg",
			"narrator/system_explanation.ogg"
		]
	}
}

const SOUND_EFFECTS := {
	"ui": {
		"menu_select": "ui/menu_select.ogg",
		"menu_confirm": "ui/menu_confirm.ogg",
		"menu_back": "ui/menu_back.ogg",
		"notification": "ui/notification.ogg",
		"achievement": "ui/achievement_unlock.ogg",
		"error": "ui/error.ogg"
	},
	"combat": {
		"sword_hit": "combat/sword_hit.ogg",
		"magic_cast": "combat/magic_cast.ogg",
		"enemy_death": "combat/enemy_death.ogg",
		"player_hurt": "combat/player_hurt.ogg",
		"critical_hit": "combat/critical_hit.ogg",
		"block": "combat/block.ogg"
	},
	"environment": {
		"door_open": "environment/door_open.ogg",
		"chest_open": "environment/chest_open.ogg",
		"trap_trigger": "environment/trap_trigger.ogg",
		"water_splash": "environment/water_splash.ogg",
		"merchant_bell": "environment/merchant_bell.ogg",
		"teleport": "environment/teleport.ogg"
	},
	"items": {
		"pickup": "items/item_pickup.ogg",
		"equip": "items/item_equip.ogg",
		"consume": "items/item_consume.ogg",
		"rare_drop": "items/rare_item_drop.ogg",
		"gold_pickup": "items/gold_pickup.ogg"
	}
}

var current_mood: AudioMood = AudioMood.SAFE
var current_track: String = ""
var ambient_environment: String = "dungeon_general"

@onready var music_player: AudioStreamPlayer = AudioStreamPlayer.new()
@onready var ambient_player: AudioStreamPlayer = AudioStreamPlayer.new()
@onready var sfx_player: AudioStreamPlayer = AudioStreamPlayer.new()
@onready var voice_player: AudioStreamPlayer = AudioStreamPlayer.new()
@onready var ui_player: AudioStreamPlayer = AudioStreamPlayer.new()

var ambient_timer: Timer
var music_fade_tween: Tween

func _ready() -> void:
	# Add audio players to the scene
	add_child(music_player)
	add_child(ambient_player)
	add_child(sfx_player)
	add_child(voice_player)
	add_child(ui_player)
	
	# Configure audio players
	music_player.bus = "Music"
	ambient_player.bus = "Ambient"
	sfx_player.bus = "SFX"
	voice_player.bus = "Voice"
	ui_player.bus = "UI"
	
	# Set up ambient sound timer
	ambient_timer = Timer.new()
	add_child(ambient_timer)
	ambient_timer.timeout.connect(_play_random_ambient_sound)
	
	# Create tween for music fading
	music_fade_tween = Tween.new()
	add_child(music_fade_tween)
	
	# Start with safe room music
	change_audio_mood(AudioMood.SAFE, "Game initialization")

func change_audio_mood(new_mood: AudioMood, reason: String = "") -> void:
	"""Change the overall audio mood and music"""
	var old_mood = current_mood
	current_mood = new_mood
	
	# Emit mood change signal
	emit_signal("audio_mood_changed", AudioMood.keys()[old_mood], AudioMood.keys()[new_mood])
	
	# Change background music
	_change_background_music(new_mood, reason)
	
	print("🎵 Audio mood changed to %s (%s)" % [AudioMood.keys()[new_mood], reason])

func _change_background_music(mood: AudioMood, reason: String) -> void:
	"""Change background music with fade transition"""
	if not MUSIC_TRACKS.has(mood):
		return
	
	var tracks = MUSIC_TRACKS[mood]
	if tracks.size() == 0:
		return
	
	# Select random track for the mood
	var track_data = tracks[randi() % tracks.size()]
	var new_track = track_data.file
	
	if new_track == current_track:
		return # Already playing this track
	
	# Load new audio stream
	var audio_stream = load("res://audio/music/" + new_track)
	if not audio_stream:
		print("Warning: Could not load music track: " + new_track)
		return
	
	# Fade out current music, then fade in new music
	if music_player.playing:
		music_fade_tween.tween_property(music_player, "volume_db", -80, 1.0)
		await music_fade_tween.finished
		music_player.stop()
	
	# Set new track
	music_player.stream = audio_stream
	music_player.volume_db = track_data.volume
	
	# Fade in new music
	if track_data.loop:
		music_player.volume_db = -80
		music_player.play()
		music_fade_tween.tween_property(music_player, "volume_db", track_data.volume, 1.0)
	else:
		music_player.play()
	
	current_track = new_track
	emit_signal("music_track_changed", new_track, reason)

func change_ambient_environment(environment: String) -> void:
	"""Change ambient sound environment"""
	if not AMBIENT_SOUNDS.has(environment):
		return
	
	ambient_environment = environment
	
	# Restart ambient timer with new environment
	_setup_ambient_sounds()
	
	print("🌫️ Ambient environment changed to: " + environment)

func _setup_ambient_sounds() -> void:
	"""Setup ambient sound playback for current environment"""
	var env_data = AMBIENT_SOUNDS[ambient_environment]
	var delay_range = env_data.random_delay
	
	# Set random delay for next ambient sound
	var delay = randf_range(delay_range[0], delay_range[1])
	ambient_timer.start(delay)

func _play_random_ambient_sound() -> void:
	"""Play a random ambient sound for current environment"""
	var env_data = AMBIENT_SOUNDS[ambient_environment]
	var sounds = env_data.sounds
	
	if sounds.size() == 0:
		return
	
	var sound_file = sounds[randi() % sounds.size()]
	var audio_stream = load("res://audio/ambient/" + sound_file)
	
	if audio_stream:
		ambient_player.stream = audio_stream
		ambient_player.volume_db = env_data.volume
		ambient_player.play()
	
	# Schedule next ambient sound
	_setup_ambient_sounds()

func play_voice_line(character: String, line_category: String, context: String = "") -> void:
	"""Play voice line for character"""
	if not VOICE_LINES.has(character):
		return
	
	var character_lines = VOICE_LINES[character]
	if not character_lines.has(line_category):
		return
	
	var lines = character_lines[line_category]
	if lines.size() == 0:
		return
	
	var line_file = lines[randi() % lines.size()]
	var audio_stream = load("res://audio/voice/" + line_file)
	
	if audio_stream:
		voice_player.stream = audio_stream
		voice_player.play()
		
		emit_signal("voice_line_played", character, line_category)
		print("🎤 " + character + " voice line: " + line_category)

func play_sound_effect(category: String, effect: String, volume_modifier: float = 0.0) -> void:
	"""Play a sound effect"""
	if not SOUND_EFFECTS.has(category):
		return
	
	var category_sounds = SOUND_EFFECTS[category]
	if not category_sounds.has(effect):
		return
	
	var sound_file = category_sounds[effect]
	var audio_stream = load("res://audio/sfx/" + sound_file)
	
	if audio_stream:
		# Use appropriate player based on category
		var player = ui_player if category == "ui" else sfx_player
		
		player.stream = audio_stream
		player.volume_db += volume_modifier
		player.play()

# Game event handlers
func handle_floor_change(floor: int) -> void:
	"""Handle audio changes when floor changes"""
	# Determine mood based on floor type
	var new_mood = AudioMood.EXPLORATION
	var environment = "dungeon_general"
	
	if floor == 1:
		new_mood = AudioMood.SAFE
		environment = "safe_room"
	elif floor % 6 == 0:  # Boss floors
		new_mood = AudioMood.BOSS_FIGHT
		environment = "boss_room"
	elif floor % 4 == 0:  # Water floors
		environment = "water_level"
	
	change_audio_mood(new_mood, "Floor " + str(floor) + " entered")
	change_ambient_environment(environment)
	
	# Play narrator introduction for key floors
	if floor in [1, 6, 12, 18]:
		play_voice_line("narrator", "floor_introduction")

func handle_combat_start() -> void:
	"""Handle audio when combat starts"""
	change_audio_mood(AudioMood.TENSION, "Combat initiated")
	play_sound_effect("combat", "sword_hit")
	
	# Chance for Carl to have a combat reaction
	if randf() < 0.3:
		play_voice_line("carl", "combat_start")

func handle_boss_encounter() -> void:
	"""Handle audio for boss encounters"""
	change_audio_mood(AudioMood.BOSS_FIGHT, "Boss encounter")
	play_voice_line("carl", "boss_encounter")

func handle_story_beat(beat_id: String) -> void:
	"""Handle audio for story beats"""
	change_audio_mood(AudioMood.DRAMATIC, "Story beat: " + beat_id)
	
	# Play appropriate narrator or character lines
	match beat_id:
		"tutorial_start":
			play_voice_line("narrator", "story_beats")
		"ratings_revelation":
			play_voice_line("carl", "story_reactions")
		"resistance_contact":
			play_voice_line("carl", "story_reactions")

func handle_ai_commentary(ai_name: String, commentary: String) -> void:
	"""Handle audio for AI commentary"""
	var ai_key = ai_name.to_lower()
	if VOICE_LINES["ai_overlords"].has(ai_key):
		play_voice_line("ai_overlords", ai_key)

func handle_isolation_moment() -> void:
	"""Handle audio for moments of isolation - Carl's solo journey"""
	if randf() < 0.3:
		play_voice_line("carl", "isolation")

func handle_humanity_moment() -> void:
	"""Handle audio for moments that showcase Carl's humanity"""
	if randf() < 0.4:
		play_voice_line("carl", "humanity")

func handle_player_event(event: String, context: Dictionary = {}) -> void:
	"""Handle player-related audio events"""
	match event:
		"level_up":
			change_audio_mood(AudioMood.VICTORY, "Player level up")
			play_voice_line("carl", "level_up")
			play_sound_effect("ui", "achievement")
		"low_health":
			if randf() < 0.4:
				play_voice_line("carl", "low_health")
		"item_found":
			play_sound_effect("items", "pickup")
			if context.get("rare", false):
				play_sound_effect("items", "rare_drop")
			if randf() < 0.2:
				play_voice_line("carl", "item_found")
		"game_over":
			change_audio_mood(AudioMood.DESPAIR, "Game over")
		"victory":
			change_audio_mood(AudioMood.VICTORY, "Game completed")
		"moral_choice":
			handle_humanity_moment()
		"alone_in_dungeon":
			handle_isolation_moment()

func handle_ui_event(event: String) -> void:
	"""Handle UI sound effects"""
	match event:
		"menu_select":
			play_sound_effect("ui", "menu_select")
		"menu_confirm":
			play_sound_effect("ui", "menu_confirm")
		"menu_back":
			play_sound_effect("ui", "menu_back")
		"notification":
			play_sound_effect("ui", "notification")
		"achievement":
			play_sound_effect("ui", "achievement")
		"error":
			play_sound_effect("ui", "error")

func set_master_volume(volume: float) -> void:
	"""Set master audio volume"""
	AudioServer.set_bus_volume_db(0, linear_to_db(volume))

func set_music_volume(volume: float) -> void:
	"""Set music volume"""
	var music_bus = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(volume))

func set_sfx_volume(volume: float) -> void:
	"""Set sound effects volume"""
	var sfx_bus = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(volume))

func set_voice_volume(volume: float) -> void:
	"""Set voice volume"""
	var voice_bus = AudioServer.get_bus_index("Voice")
	AudioServer.set_bus_volume_db(voice_bus, linear_to_db(volume))

func create_audio_test_sequence() -> void:
	"""Create an audio test sequence to showcase the system"""
	print("🎵 Starting Enhanced Audio Test Sequence...")
	
	# Test mood changes
	await get_tree().create_timer(1.0).timeout
	change_audio_mood(AudioMood.EXPLORATION, "Audio test")
	
	await get_tree().create_timer(3.0).timeout
	change_audio_mood(AudioMood.TENSION, "Audio test")
	
	await get_tree().create_timer(2.0).timeout
	change_audio_mood(AudioMood.BOSS_FIGHT, "Audio test")
	
	await get_tree().create_timer(3.0).timeout
	change_audio_mood(AudioMood.VICTORY, "Audio test")
	
	# Test voice lines
	await get_tree().create_timer(1.0).timeout
	play_voice_line("carl", "level_up")
	
	await get_tree().create_timer(2.0).timeout
	play_voice_line("carl", "humanity")
	
	# Test sound effects
	await get_tree().create_timer(1.0).timeout
	play_sound_effect("ui", "achievement")
	
	await get_tree().create_timer(1.0).timeout
	play_sound_effect("combat", "critical_hit")
	
	# Return to safe mood
	await get_tree().create_timer(2.0).timeout
	change_audio_mood(AudioMood.SAFE, "Audio test complete")
	
	print("🎵 Enhanced Audio Test Sequence Complete!")

func save_audio_settings() -> Dictionary:
	"""Save audio system settings"""
	return {
		"current_mood": current_mood,
		"current_track": current_track,
		"ambient_environment": ambient_environment,
		"master_volume": db_to_linear(AudioServer.get_bus_volume_db(0)),
		"music_volume": db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))),
		"sfx_volume": db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))),
		"voice_volume": db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Voice")))
	}

func load_audio_settings(data: Dictionary) -> void:
	"""Load audio system settings"""
	current_mood = data.get("current_mood", AudioMood.SAFE)
	current_track = data.get("current_track", "")
	ambient_environment = data.get("ambient_environment", "dungeon_general")
	
	set_master_volume(data.get("master_volume", 1.0))
	set_music_volume(data.get("music_volume", 0.8))
	set_sfx_volume(data.get("sfx_volume", 1.0))
	set_voice_volume(data.get("voice_volume", 0.9))