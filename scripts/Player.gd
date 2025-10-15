extends CharacterBody2D

## Player controller handling movement and input
## Emits signals for game state changes and coordinates with dungeon systems

signal moved(new_room: Vector2i)

## Current room position in the dungeon grid
var room: Vector2i = Vector2i.ZERO
## Whether player input is currently locked (during events, combat, etc.)
var locked: bool = false

@onready var move_audio: AudioStreamPlayer2D = $MoveAudio
@onready var hit_audio: AudioStreamPlayer2D = $HitAudio
@onready var death_audio: AudioStreamPlayer2D = $DeathAudio

## Set the player's room position and update world position
func set_room(new_room: Vector2i) -> void:
    room = new_room
    # Snap the player to the world-space origin of the selected room tile
    position = Vector2(room) * GameConstants.TILE_SIZE

## Lock or unlock player input (for events, combat, menus, etc.)
func set_locked(value: bool) -> void:
    locked = value

## Handle player movement input with validation
func _unhandled_input(event: InputEvent) -> void:
    if locked or not event is InputEventKey:
        return
    
    var dir := Vector2i.ZERO
    
    # Process directional input
    if event.is_action_pressed("ui_left"):
        dir.x = -1
    elif event.is_action_pressed("ui_right"):
        dir.x = 1
    elif event.is_action_pressed("ui_up"):
        dir.y = -1
    elif event.is_action_pressed("ui_down"):
        dir.y = 1

    if dir != Vector2i.ZERO:
        var new_room = room + dir
        
        # Validate movement is within reasonable bounds before processing
        if abs(new_room.x) > 1000 or abs(new_room.y) > 1000:
            push_warning("Player attempted to move to invalid position: %s" % new_room)
            return
        
        set_room(new_room)
        moved.emit(room)
        
        # Notify dungeon system of player movement
        var dungeon_nodes = get_tree().get_nodes_in_group("dungeon")
        if dungeon_nodes.size() > 0:
            dungeon_nodes[0]._on_player_moved(room)
        else:
            push_warning("No dungeon controller found in scene tree")
        
        # Play movement audio if available
        if move_audio:
            move_audio.play()

func play_hit_sound() -> void:
    hit_audio.play()

func play_death_sound() -> void:
    death_audio.play()
