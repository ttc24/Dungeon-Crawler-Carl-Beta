extends Node
class_name AudioAutoload

## Enhanced audio system with sound management and categories

var master_volume: float = 1.0
var sfx_volume: float = 1.0
var music_volume: float = 0.7
var current_music: AudioStreamPlayer
var sound_effects: Dictionary = {}

# Sound effect categories
enum SoundType {
    SFX,
    MUSIC,
    UI
}

func _ready() -> void:
    # Load default audio if available
    _preload_sounds()

func _preload_sounds() -> void:
    # This would load sound files from the audio directory
    # For now, we'll use placeholders
    pass

func play_sound(stream: AudioStream, volume_db: float = 0.0, sound_type: SoundType = SoundType.SFX) -> AudioStreamPlayer:
    var player := AudioStreamPlayer.new()
    player.stream = stream
    
    # Apply volume based on type and master volume
    var final_volume := volume_db
    match sound_type:
        SoundType.SFX:
            final_volume += linear_to_db(sfx_volume * master_volume)
        SoundType.MUSIC:
            final_volume += linear_to_db(music_volume * master_volume)
        SoundType.UI:
            final_volume += linear_to_db(sfx_volume * master_volume * 0.8)
    
    player.volume_db = final_volume
    add_child(player)
    player.finished.connect(player.queue_free)
    player.play()
    
    return player

func play_sound_by_name(sound_name: String, volume_db: float = 0.0, sound_type: SoundType = SoundType.SFX) -> void:
    if sound_effects.has(sound_name):
        play_sound(sound_effects[sound_name], volume_db, sound_type)
    else:
        # Create a simple beep or placeholder sound
        _play_placeholder_sound(sound_name, volume_db, sound_type)

func play_music(stream: AudioStream, fade_in: bool = true) -> void:
    # Stop current music
    if current_music and is_instance_valid(current_music):
        if fade_in:
            var tween := create_tween()
            tween.tween_property(current_music, "volume_db", -60.0, 0.5)
            tween.tween_callback(current_music.queue_free)
        else:
            current_music.queue_free()
    
    # Start new music
    current_music = AudioStreamPlayer.new()
    current_music.stream = stream
    current_music.volume_db = linear_to_db(music_volume * master_volume) + (20.0 if fade_in else 0.0)
    add_child(current_music)
    current_music.play()
    
    # Fade in if requested
    if fade_in:
        var tween := create_tween()
        tween.tween_property(current_music, "volume_db", linear_to_db(music_volume * master_volume), 0.5)

func stop_music(fade_out: bool = true) -> void:
    if not current_music or not is_instance_valid(current_music):
        return
    
    if fade_out:
        var tween := create_tween()
        tween.tween_property(current_music, "volume_db", -60.0, 0.5)
        tween.tween_callback(current_music.queue_free)
        current_music = null
    else:
        current_music.queue_free()
        current_music = null

func set_master_volume(volume: float) -> void:
    master_volume = clamp(volume, 0.0, 1.0)
    _update_all_volumes()

func set_sfx_volume(volume: float) -> void:
    sfx_volume = clamp(volume, 0.0, 1.0)
    _update_all_volumes()

func set_music_volume(volume: float) -> void:
    music_volume = clamp(volume, 0.0, 1.0)
    if current_music and is_instance_valid(current_music):
        current_music.volume_db = linear_to_db(music_volume * master_volume)

func _update_all_volumes() -> void:
    # Update music volume
    if current_music and is_instance_valid(current_music):
        current_music.volume_db = linear_to_db(music_volume * master_volume)
    
    # Note: Individual sound effects can't be updated once playing
    # This affects future sound effects only

func _play_placeholder_sound(sound_name: String, volume_db: float, sound_type: SoundType) -> void:
    # Create a procedural sound effect as placeholder
    var player := AudioStreamPlayer.new()
    
    # Generate a simple tone based on the sound name
    var frequency := 440.0 # A4
    match sound_name:
        "hit", "attack":
            frequency = 200.0 # Lower pitch for impacts
        "heal", "pickup":
            frequency = 660.0 # Higher pitch for positive sounds
        "menu", "click":
            frequency = 800.0 # Crisp for UI sounds
        "death":
            frequency = 150.0 # Very low for dramatic effect
        "level_up":
            frequency = 880.0 # High and bright
        _:
            frequency = 330.0 # Default
    
    # Create a simple sine wave (this is a placeholder - in a real game you'd load actual audio files)
    var stream := AudioStreamGenerator.new()
    stream.buffer_length = 0.2
    
    # Apply volume and play
    var final_volume := volume_db
    match sound_type:
        SoundType.SFX:
            final_volume += linear_to_db(sfx_volume * master_volume)
        SoundType.MUSIC:
            final_volume += linear_to_db(music_volume * master_volume)
        SoundType.UI:
            final_volume += linear_to_db(sfx_volume * master_volume * 0.8)
    
    player.stream = stream
    player.volume_db = final_volume
    add_child(player)
    
    # Auto-remove after playing
    get_tree().create_timer(0.2).timeout.connect(player.queue_free)
    player.play()

func play_combat_sound(sound_type: String) -> void:
    match sound_type:
        "hit":
            play_sound_by_name("hit", -5.0)
        "critical":
            play_sound_by_name("critical", 0.0)
        "miss":
            play_sound_by_name("miss", -10.0)
        "death":
            play_sound_by_name("death", -2.0)
        "level_up":
            play_sound_by_name("level_up", 2.0)
        "heal":
            play_sound_by_name("heal", -3.0)
        _:
            play_sound_by_name(sound_type)

func play_ui_sound(sound_type: String) -> void:
    match sound_type:
        "click", "button":
            play_sound_by_name("click", -8.0, SoundType.UI)
        "hover":
            play_sound_by_name("hover", -12.0, SoundType.UI)
        "error":
            play_sound_by_name("error", -5.0, SoundType.UI)
        "success":
            play_sound_by_name("success", -5.0, SoundType.UI)
        _:
            play_sound_by_name(sound_type, -8.0, SoundType.UI)

func save_audio_settings() -> void:
    var config := ConfigFile.new()
    config.set_value("audio", "master_volume", master_volume)
    config.set_value("audio", "sfx_volume", sfx_volume)
    config.set_value("audio", "music_volume", music_volume)
    config.save("user://audio_settings.cfg")

func load_audio_settings() -> void:
    var config := ConfigFile.new()
    if config.load("user://audio_settings.cfg") == OK:
        master_volume = config.get_value("audio", "master_volume", 1.0)
        sfx_volume = config.get_value("audio", "sfx_volume", 1.0)
        music_volume = config.get_value("audio", "music_volume", 0.7)
