extends Node2D
class_name Dungeon

## Main dungeon controller that manages game flow and progression

signal floor_completed(floor_number: int)
signal game_over(reason: String)
signal player_level_up(new_level: int)
signal game_completed()

const Combat = preload("res://scripts/Combat.gd")

var screen_width: int
var screen_height: int
var max_floors: int

var rooms: Array = []
var visible: Array = []
var exit_room: Vector2i = Vector2i.ZERO
var floor: int = 1
var boss_room: Vector2i = Vector2i(-1, -1)
var boss_fight_active: bool = false

var player_data: Dictionary = {}
var enemy_list: Array = []
var item_list: Array = []
var bosses: Array = []
var floor_map: Array = []
var floor_rules: Dictionary = {}
var merchant_location: Variant = null
var treasure_rooms: Array = []
var hazards: Array = []
var current_merchant: Dictionary = {}

var fov_image: Image
var fov_texture: ImageTexture

# Enhanced systems
@onready var achievements := Achievements.new()
@onready var tutorial := Tutorial.new()
@onready var settings := Settings.new()
@onready var game_modes := GameModes.new()
@onready var faction_system := FactionSystem.new()
@onready var apocalypse_backstory := ApocalypseBackstory.new()
@onready var story_progression := StoryProgression.new()
@onready var ai_overlords := AIOverlords.new()
@onready var enhanced_audio := EnhancedAudio.new()
var game_over_triggered := false
var current_floor := 1

@onready var ground: TileMap = $Ground
@onready var walls: TileMap = $Walls
@onready var fog: ColorRect = $FogOfWar
@onready var player: Node = $YSort/Player
@onready var enemies: Node = $YSort/Enemies
@onready var hud: CanvasLayer = $UI
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
    # Add enhanced systems as children
    add_child(achievements)
    add_child(tutorial)
    add_child(settings)
    add_child(game_modes)
    add_child(faction_system)
    add_child(apocalypse_backstory)
    add_child(story_progression)
    add_child(ai_overlords)
    add_child(enhanced_audio)
    add_to_group("dungeon")
    # Initialize screen dimensions with validation
    var configured_width := int(Config.instance._data.get("screen_width", GameConstants.DEFAULT_SCREEN_WIDTH))
    if configured_width <= 0:
        EventBus.emit_system_error("Dungeon", "Invalid screen_width (%d) found in config" % configured_width)
        screen_width = GameConstants.DEFAULT_SCREEN_WIDTH
    else:
        screen_width = configured_width
    
    var configured_height := int(Config.instance._data.get("screen_height", GameConstants.DEFAULT_SCREEN_HEIGHT))
    if configured_height <= 0:
        EventBus.emit_system_error("Dungeon", "Invalid screen_height (%d) found in config" % configured_height)
        screen_height = GameConstants.DEFAULT_SCREEN_HEIGHT
    else:
        screen_height = configured_height
    max_floors = int(Config.instance._data.get("max_floors", 1))
    var saved := Save.load_run()
    var spawn := Vector2i(screen_width / 2, screen_height / 2)
    # Check if this is a New Game Plus run
    var is_ng_plus := false
    if not saved.is_empty():
        floor = int(saved.get("floor", floor))
        current_floor = floor
        if saved.has("ng_plus") and saved["ng_plus"] > 0:
            is_ng_plus = true
            print("Continuing New Game Plus run #" + str(saved["ng_plus"]))
        
        player_data = saved.get("player", player_data)
        var pos_arr = saved.get("position", [spawn.x, spawn.y])
        if pos_arr.size() == 2:
            spawn = Vector2i(pos_arr[0], pos_arr[1])
        
        # Load story system data
        if saved.has("story"):
            call_deferred("_load_story_data", saved)
        if saved.has("factions"):
            call_deferred("_load_faction_data", saved)
        if saved.has("backstory"):
            call_deferred("_load_backstory_data", saved)
        if saved.has("ai_overlords"):
            call_deferred("_load_ai_data", saved)
        if saved.has("audio"):
            call_deferred("_load_audio_data", saved)
    _init_arrays()
    _init_fog_texture()
    _load_floor_data()
    _generate_dungeon()
    _load_combat_data()
    hud.retire.connect(_on_retire)
    hud.update_hp(player_data.get("hp", 0))
    hud.update_floor(floor)
    hud.update_inventory(player_data.get("loot", []))
    player.set_room(spawn)
    _update_fov()
    _paint_tilemaps()
    
    # Initialize story systems
    _initialize_story_systems()

func _init_arrays() -> void:
    rooms.resize(screen_width)
    visible.resize(screen_width)
    for x in range(screen_width):
        rooms[x] = []
        visible[x] = []
        for y in range(screen_height):
            rooms[x].append(0)
            visible[x].append(0)

func _init_fog_texture() -> void:
    var fog_width := max(screen_width, 1)
    var fog_height := max(screen_height, 1)
    if fog_width != screen_width or fog_height != screen_height:
        push_warning("Clamped fog texture size from %dx%d to %dx%d." % [screen_width, screen_height, fog_width, fog_height])
    fov_image = Image.create(fog_width, fog_height, false, Image.FORMAT_L8)
    fov_texture = ImageTexture.create_from_image(fov_image)
    fog.material.set_shader_parameter("fov_tex", fov_texture)

func _generate_dungeon() -> void:
    if floor_map.size() > 0:
        for y in range(min(screen_height, floor_map.size())):
            var row = floor_map[y]
            if row is Array:
                for x in range(min(screen_width, row.size())):
                    rooms[x][y] = int(row[x])
    else:
        # Use enhanced floor generation
        var floor_layout := FloorGenerator.generate_floor_layout(floor, screen_width, screen_height)
        var generated_map: Array = floor_layout.get("map", [])
        
        for y in range(min(screen_height, generated_map.size())):
            var row = generated_map[y]
            if row is Array:
                for x in range(min(screen_width, row.size())):
                    rooms[x][y] = row[x]
        
        # Store special room locations
        var special_rooms := floor_layout.get("special_rooms", {})
        if special_rooms.has("boss"):
            boss_room = special_rooms["boss"]
        
        # Store floor rules and merchant info
        floor_rules = floor_layout.get("rule_mods", {})
        merchant_location = floor_layout.get("merchant_location")
        treasure_rooms = floor_layout.get("treasure_rooms", [])
        hazards = floor_layout.get("hazards", [])
        
    exit_room = boss_room if boss_room != Vector2i(-1, -1) else Vector2i(screen_width - 2, screen_height - 2)
    if exit_room.x >= 0 and exit_room.x < screen_width and exit_room.y >= 0 and exit_room.y < screen_height:
        rooms[exit_room.x][exit_room.y] = FloorGenerator.RoomType.EXIT

func _paint_tilemaps() -> void:
    ground.clear()
    walls.clear()
    for x in range(screen_width):
        for y in range(screen_height):
            var v = rooms[x][y]
            if v == 0:
                walls.set_cell(0, Vector2i(x, y), 0)
            else:
                ground.set_cell(0, Vector2i(x, y), 0)

func _update_fov() -> void:
    var radius := GameConstants.FOV_RADIUS
    var changed: Array = []
    for x in range(screen_width):
        for y in range(screen_height):
            if visible[x][y] == 2:
                visible[x][y] = 1
                changed.append(Vector2i(x, y))
    for dx in range(-radius, radius + 1):
        for dy in range(-radius, radius + 1):
            if abs(dx) + abs(dy) > radius:
                continue
            var pos := player.room + Vector2i(dx, dy)
            if pos.x >= 0 and pos.x < screen_width and pos.y >= 0 and pos.y < screen_height:
                if visible[pos.x][pos.y] != 2:
                    visible[pos.x][pos.y] = 2
                    changed.append(pos)
    if not changed.is_empty():
        _update_fog(changed)

func _update_fog(changed: Array) -> void:
    for pos in changed:
        var v: int = visible[pos.x][pos.y]
        var c: int = 0
        if v == 1:
            c = 128
        elif v == 2:
            c = 255
        fov_image.set_pixel(pos.x, pos.y, Color8(c, c, c))
    fov_texture.update(fov_image)
    fog.visible = true

func _load_combat_data() -> void:
    var parsed = ModLoader.load_json("player.json")
    if typeof(parsed) == TYPE_DICTIONARY:
        player_data = parsed
        # Initialize new inventory system
        Inventory.initialize_player_inventory(player_data)
        Shop.initialize_player_gold(player_data)
        
    parsed = ModLoader.load_json("enemies.json")
    if typeof(parsed) == TYPE_ARRAY:
        var hp_mult = Config.instance.getf("enemy_hp_mult", 1.0)
        var dmg_mult = Config.instance.getf("enemy_dmg_mult", 1.0)
        for e in parsed:
            if typeof(e) == TYPE_DICTIONARY:
                var stats: Array = e.get("stats", [])
                if stats.size() > 0:
                    stats[0] = int(round(stats[0] * hp_mult))
                if stats.size() > 2:
                    stats[2] = int(round(stats[2] * dmg_mult))
        enemy_list = parsed
    
    parsed = ModLoader.load_json("items.json")
    if typeof(parsed) == TYPE_DICTIONARY:
        item_list = parsed.get("shop", []) + parsed.get("rare", [])
    elif typeof(parsed) == TYPE_ARRAY:
        # Handle legacy array format or converted new format
        item_list = parsed

    # Use ModLoader for bosses as well to support new format
    parsed = ModLoader.load_json("bosses.json")
    if typeof(parsed) == TYPE_ARRAY:
        var hp_mult = Config.instance.getf("enemy_hp_mult", 1.0)
        var dmg_mult = Config.instance.getf("enemy_dmg_mult", 1.0)
        
        for b in parsed:
            if typeof(b) != TYPE_DICTIONARY:
                continue
                
            var stats = b.get("stats", [])
            var boss = {
                "name": b.get("name", "Boss"),
                "hp": stats.size() > 0 ? int(round(stats[0] * hp_mult)) : 50,
                "max_hp": stats.size() > 0 ? int(round(stats[0] * hp_mult)) : 50,
                "attack": stats.size() > 1 ? int(round(stats[1] * dmg_mult)) : 5,
                "defense": stats.size() > 2 ? stats[2] : 0,
                "xp": stats.size() > 3 ? stats[3] : 20,
                "ability": b.get("ability", ""),
                "loot": b.get("loot", [])
            }
            bosses.append(boss)
    else:
        EventBus.emit_system_error("Dungeon", "Failed to load boss data or invalid format")

func _load_floor_data() -> void:
    floor_map = []
    var fname := ""
    if floor == 1:
        fname = "res://data/floors/01_intro.json"
    elif floor == 18:
        fname = "res://data/floors/18_final.json"
    else:
        fname = "res://data/floors/%02d_floor.json" % floor
    var file := FileAccess.open(fname, FileAccess.READ)
    if file:
        var floor_data = JSON.parse_string(file.get_as_text())
        if typeof(floor_data) == TYPE_DICTIONARY:
            var arr = floor_data.get("boss_room", [])
            if arr.size() == 2:
                boss_room = Vector2i(arr[0], arr[1])
            var m = floor_data.get("map", [])
            if m is Array:
                floor_map = m
        file.close()

func _start_boss_fight() -> void:
    if bosses.is_empty():
        return
    boss_fight_active = true
    player.set_locked(true)
    var idx := clamp(floor - 1, 0, bosses.size() - 1)
    var boss = bosses[idx].duplicate(true)
    hud.show_boss(boss.get("name", "Boss"), boss.get("hp", 0))
    camera.add_trauma(1.0)
    hud.play_sound("boss")
    var result := Combat.run(player_data, boss)
    player_data = result.get("player", player_data)
    hud.update_hp(player_data.get("hp", 0))
    for line in result.get("log", []):
        hud.append_log(line)
    if not result.get("enemy_alive", true):
        boss_fight_active = false
        player.set_locked(false)
        boss_room = Vector2i(-1, -1)
    hud.hide_boss()

func _roll_encounter(_room: Vector2i) -> void:
    if enemy_list.is_empty():
        return
    if Config.instance.rng.randf() < 0.2:
        var e = enemy_list[Config.instance.rng.randi() % enemy_list.size()]
        var stats = e.get("stats", [])
        var enemy = {
            "name": e.get("name", "Enemy"),
            "hp": stats.size() > 0 ? stats[0] : 20,
            "xp": stats.size() > 1 ? stats[1] : 5,
            "attack": stats.size() > 2 ? stats[2] : 5,
            "defense": stats.size() > 3 ? stats[3] : 0,
            "loot": []
        }
        var loot_mult = Config.instance.getf("loot_mult", 1.0)
        if not item_list.is_empty() and Config.instance.rng.randf() <= loot_mult:
            var item = item_list[Config.instance.rng.randi() % item_list.size()]
            if typeof(item) == TYPE_DICTIONARY:
                enemy["loot"] = item.get("name", "")
        var old_hp = player_data.get("hp", 0)
        camera.add_trauma(0.5)
        hud.play_sound("encounter")
        var result := Combat.run(player_data, enemy)
        player_data = result.get("player", player_data)
        hud.update_hp(player_data.get("hp", 0))
        hud.update_inventory(player_data.get("loot", []))
        for line in result.get("log", []):
            hud.append_log(line)
        if player_data.get("hp", 0) < old_hp:
            player.play_hit_sound()
        if player_data.get("hp", 0) <= 0:
            player.play_death_sound()

func _on_exit() -> void:
    complete_floor()

func complete_floor() -> void:
    current_floor += 1
    floor += 1
    
    # Check for game completion
    if current_floor > max_floors:
        win_game()
        return
    
    # Trigger achievements
    achievements.on_floor_completed(current_floor - 1, player_data)
    
    # Check for mode unlocks
    game_modes.check_unlock_requirements("", "floor_" + str(current_floor - 1) + "_complete")
    
    floor_completed.emit(current_floor - 1)
    print("Floor %d completed!" % (current_floor - 1))
    
    # Auto-save progress (preserve NG+ data if it exists)
    var save_data := {
        "floor": current_floor,
        "player": player_data,
        "position": [screen_width / 2, screen_height / 2],
        "rng_state": Config.instance.rng.state,
        "hours_elapsed": Config.instance.hours_elapsed,
        "enemy_hp_mult": Config.instance.getf("enemy_hp_mult", 1.0),
        "enemy_dmg_mult": Config.instance.getf("enemy_dmg_mult", 1.0),
        "loot_mult": Config.instance.getf("loot_mult", 1.0)
    }
    
    # Preserve NG+ data if it exists
    var current_save := Save.load_run()
    if typeof(current_save) == TYPE_DICTIONARY and current_save.has("ng_plus"):
        save_data["ng_plus"] = current_save["ng_plus"]
    
    Save.save_run(save_data)
    
    # Load next floor
    var new_floor := preload("res://scenes/DungeonRoot.tscn").instantiate()
    get_parent().add_child(new_floor)
    queue_free()

func win_game() -> void:
    if game_over_triggered:
        return
    game_over_triggered = true
    
    print("\n🎉 CONGRATULATIONS! 🎉")
    print("You have conquered the dungeon and escaped!")
    print("Final Stats:")
    print("  Level: %d" % player_data.get("level", 1))
    print("  HP: %d/%d" % [player_data.get("hp", 20), player_data.get("max_hp", 20)])
    print("  Attack: %d" % player_data.get("attack", 5))
    print("  Defense: %d" % player_data.get("defense", 2))
    
    # Trigger final achievements
    achievements.unlock_achievement("the_crawler")
    if player_data.get("level", 1) >= 10:
        achievements.unlock_achievement("max_level")
    
    # Check current difficulty/mode for unlock requirements
    var current_mode := game_modes.get_current_mode_info()
    var completion_type := current_mode["difficulty"] + "_mode_complete"
    game_modes.check_unlock_requirements("the_crawler", completion_type)
    
    # Unlock New Game Plus if not already unlocked
    if not game_modes.new_game_plus_unlocked:
        game_modes.unlock_new_game_plus()
    
    game_completed.emit()
    
    # Record score and return to menu
    Save.record_score({"floor": floor, "player": player_data})
    Save.clear_run()
    
    game_over.emit("victory")
    
    var fresh := preload("res://scenes/DungeonRoot.tscn").instantiate()
    get_parent().add_child(fresh)
    queue_free()

func start_new_game() -> void:
    current_floor = 1
    floor = 1
    game_over_triggered = false
    
    # Load base player data and apply any NG+ bonuses
    var saved := Save.load_run()
    if not saved.is_empty() and saved.has("ng_plus") and saved["ng_plus"] > 0:
        # Use NG+ enhanced character data
        player_data = saved.get("player", {})
        print("Using New Game Plus character data")
    else:
        # Load standard starting data
        player_data = ModLoader.load_json("player.json")
        if typeof(player_data) != TYPE_DICTIONARY:
            print("Failed to load player data, using defaults")
            player_data = {"hp": 20, "max_hp": 20, "attack": 5, "defense": 2, "level": 1, "xp": 0}

func _on_player_moved(new_room: Vector2i) -> void:
    Config.instance.hours_elapsed += 1
    _update_fov()
    
    # Handle special room effects
    var room_type := rooms[new_room.x][new_room.y] if new_room.x >= 0 and new_room.x < screen_width and new_room.y >= 0 and new_room.y < screen_height else 0
    _handle_room_interaction(new_room, room_type)
    
    # Notify AI Overlords of player movement (for efficiency/tactical analysis)
    ai_overlords.handle_player_action("efficient_movement", {"room_type": room_type})
    
    # Handle encounters based on room type
    var encounter_chance := FloorGenerator.get_room_encounter_chance(room_type, floor)
    if Config.instance.rng.randf() < encounter_chance:
        _roll_encounter(new_room)
    
    # Check for boss fight
    if new_room == boss_room and not boss_fight_active:
        _start_boss_fight()
        # Notify systems of boss encounter
        ai_overlords.handle_player_action("boss_encounter", {"floor": floor})
        enhanced_audio.handle_boss_encounter()
    
    # Check for floor exit
    if room_type == FloorGenerator.RoomType.EXIT and not boss_fight_active:
        _on_exit()
    
    # Check for traps
    _check_for_traps(new_room)
    
    _paint_tilemaps()

func _handle_room_interaction(room_pos: Vector2i, room_type: int) -> void:
    var effects := FloorGenerator.apply_room_effects(room_type, player_data, floor_rules)
    
    # Apply status changes
    var status_changes := effects.get("status_changes", {})
    for key in status_changes:
        player_data[key] = status_changes[key]
    
    # Show messages
    var messages := effects.get("messages", [])
    for message in messages:
        hud.append_log(message)
    
    # Handle specific room types
    match room_type:
        FloorGenerator.RoomType.MERCHANT:
            _handle_merchant_encounter(room_pos)
        FloorGenerator.RoomType.TREASURE:
            _handle_treasure_room(room_pos)
        FloorGenerator.RoomType.REST:
            hud.update_hp(player_data.get("hp", 0))

func _handle_merchant_encounter(room_pos: Vector2i) -> void:
    if room_pos == merchant_location and current_merchant.is_empty():
        current_merchant = Shop.create_merchant_encounter(floor)
        var greeting := Shop.get_merchant_dialogue(current_merchant, "greeting")
        hud.append_log("Merchant: " + greeting)
        hud.append_log("Type 'shop' to browse wares, 'sell' to sell items")

func _handle_treasure_room(room_pos: Vector2i) -> void:
    if room_pos in treasure_rooms:
        # Generate treasure
        var treasure_chance := 0.7 + (floor * 0.05)
        if Config.instance.rng.randf() < treasure_chance:
            var loot_mult := Config.instance.getf("loot_mult", 1.0)
            if not item_list.is_empty() and Config.instance.rng.randf() <= loot_mult:
                var item := item_list[Config.instance.rng.randi() % item_list.size()].duplicate(true)
                if Inventory.add_item(player_data, item):
                    hud.append_log("Found treasure: %s!" % item.get("name", "Unknown Item"))
                    hud.update_inventory(player_data.get("inventory", []))
                else:
                    hud.append_log("Found treasure but inventory is full!")
        
        # Remove from treasure rooms list so it can't be looted again
        treasure_rooms.erase(room_pos)

func _check_for_traps(room_pos: Vector2i) -> void:
    for trap in hazards:
        if trap.get("position") == room_pos and not trap.get("triggered", false):
            trap["triggered"] = true
            _trigger_trap(trap)
            break

func _trigger_trap(trap: Dictionary) -> void:
    var trap_type := trap.get("type", "spike")
    var damage := 0
    var message := ""
    
    match trap_type:
        "spike":
            damage = 3 + Config.instance.rng.randi_range(0, 2)
            message = "Sharp spikes pierce you for %d damage!" % damage
        "poison_dart":
            damage = 2
            player_data["status_effects"] = player_data.get("status_effects", {})
            player_data["status_effects"]["poison"] = 3
            message = "A poison dart hits you for %d damage and poisons you!" % damage
        "explosive":
            damage = 5 + Config.instance.rng.randi_range(0, 3)
            message = "An explosion rocks the room for %d damage!" % damage
        "net":
            player_data["status_effects"] = player_data.get("status_effects", {})
            player_data["status_effects"]["slowed"] = 2
            message = "You're caught in a net and slowed!"
        "teleport":
            var new_x := Config.instance.rng.randi_range(1, screen_width - 2)
            var new_y := Config.instance.rng.randi_range(1, screen_height - 2)
            if rooms[new_x][new_y] != FloorGenerator.RoomType.EMPTY:
                player.set_room(Vector2i(new_x, new_y))
                message = "You're teleported to a different location!"
            else:
                message = "The teleportation trap fizzles out..."
        _:
            damage = 2
            message = "You trigger a hidden trap for %d damage!" % damage
    
    if damage > 0:
        player_data["hp"] = max(0, player_data.get("hp", 0) - damage)
        hud.update_hp(player_data.get("hp", 0))
        if player_data.get("hp", 0) <= 0:
            player.play_death_sound()
    
    hud.append_log(message)
    camera.add_trauma(0.3)

func _on_retire() -> void:
    Save.record_score({"floor": floor, "player": player_data})
    Save.clear_run()
    var fresh := preload("res://scenes/DungeonRoot.tscn").instantiate()
    get_parent().add_child(fresh)
    queue_free()

## Load floor data from JSON files and validate structure
func _load_floor_data() -> void:
    var floor_file := "floors/%02d_*.json" % floor
    var floor_data = ModLoader.load_json(floor_file)
    if floor_data.is_empty():
        EventBus.emit_system_error("Dungeon", "Failed to load floor data for floor %d" % floor)
        return
    
    # Validate floor data using schemas
    var validated_data = DataSchemas.validate_floor_data(floor_data, screen_width, screen_height)
    
    # Apply validated floor rules
    floor_rules = validated_data.get("rule_mods", {})
    floor_map = validated_data.get("map", [])
    boss_room = validated_data.get("boss_room", Vector2i(screen_width - 2, screen_height - 2))

## Load combat data (enemies, items, etc.) - This is now handled in the main _load_combat_data function above
## This duplicate function has been removed and consolidated

func _initialize_story_systems() -> void:
    """Initialize all story and narrative systems"""
    # Connect story system signals
    story_progression.story_beat_triggered.connect(_on_story_beat_triggered)
    story_progression.character_moment_unlocked.connect(_on_character_moment_unlocked)
    story_progression.narrative_choice_presented.connect(_on_narrative_choice_presented)
    
    faction_system.faction_unlocked.connect(_on_faction_unlocked)
    faction_system.faction_reputation_changed.connect(_on_faction_reputation_changed)
    faction_system.faction_reward_earned.connect(_on_faction_reward_earned)
    
    apocalypse_backstory.backstory_segment_viewed.connect(_on_backstory_viewed)
    apocalypse_backstory.lore_unlocked.connect(_on_lore_unlocked)
    
    # Connect AI Overlord system signals
    ai_overlords.ai_commentary_triggered.connect(_on_ai_commentary_triggered)
    ai_overlords.ai_intervention.connect(_on_ai_intervention)
    ai_overlords.ai_favor_changed.connect(_on_ai_favor_changed)
    
    # Connect Enhanced Audio system signals
    enhanced_audio.music_track_changed.connect(_on_music_track_changed)
    enhanced_audio.voice_line_played.connect(_on_voice_line_played)
    
    # Initialize faction unlocks for current floor
    faction_system.unlock_faction_by_floor(floor)
    
    # Initialize story progression
    story_progression.advance_to_floor(floor)
    
    # Initialize AI Overlords system
    ai_overlords.advance_floor(floor)
    
    # Initialize Enhanced Audio system
    enhanced_audio.handle_floor_change(floor)
    
    # Unlock backstory elements
    apocalypse_backstory.unlock_lore_by_floor(floor)
    apocalypse_backstory.unlock_backstory_by_floor(floor)
    
    # Show intro sequence for new games
    if floor == 1 and not player_data.has("story_initialized"):
        call_deferred("_show_intro_sequence")
        player_data["story_initialized"] = true

func _show_intro_sequence() -> void:
    """Show the apocalypse introduction for new players"""
    await get_tree().process_frame
    apocalypse_backstory.show_intro_sequence()

func _on_exit() -> void:
    """Override exit function to include story progression"""
    floor += 1
    current_floor = floor
    
    # Trigger story events for floor completion
    story_progression.advance_to_floor(floor)
    faction_system.unlock_faction_by_floor(floor)
    apocalypse_backstory.unlock_lore_by_floor(floor)
    apocalypse_backstory.unlock_backstory_by_floor(floor)
    
    # Update AI and Audio systems for new floor
    ai_overlords.advance_floor(floor)
    enhanced_audio.handle_floor_change(floor)
    
    # Trigger faction events
    faction_system.handle_story_event("floor_completed", floor - 1, {"performance": "normal"})
    
    hud.append_log("Advancing to floor %d..." % floor)
    
    # Check for game completion
    if floor > max_floors:
        _on_game_complete()
        return
    
    # Save with story data
    _save_with_story_data()
    
    # Generate new floor
    _generate_dungeon()
    _paint_tilemaps()
    
    # Reset player position
    var spawn := Vector2i(screen_width / 2, screen_height / 2)
    player.set_room(spawn)
    _update_fov()
    
    hud.update_floor(floor)
    floor_completed.emit(floor - 1)

func _save_with_story_data() -> void:
    """Save game state including story progression"""
    var save_data = {
        "floor": floor,
        "player": player_data,
        "position": [player.room.x, player.room.y],
        "story": story_progression.save_story_data(),
        "factions": faction_system.save_faction_data(),
        "backstory": apocalypse_backstory.save_backstory_data(),
        "ai_overlords": ai_overlords.save_ai_data(),
        "audio": enhanced_audio.save_audio_settings()
    }
    
    # Preserve NG+ data if it exists
    var existing_save = Save.load_run()
    if existing_save.has("ng_plus"):
        save_data["ng_plus"] = existing_save["ng_plus"]
    
    Save.save_run(save_data)

# Story system event handlers
func _on_story_beat_triggered(beat_id: String, floor_num: int) -> void:
    hud.append_log("[Story] " + beat_id + " triggered on floor " + str(floor_num))

func _on_character_moment_unlocked(character: String, moment: String) -> void:
    hud.append_log("[Character] " + character + " development: " + moment)

func _on_narrative_choice_presented(choice_id: String, options: Array) -> void:
    hud.append_log("[Choice] " + choice_id + " presented with " + str(options.size()) + " options")

func _on_faction_unlocked(faction_id: String) -> void:
    var faction_info = faction_system.get_faction_info(faction_id)
    hud.append_log("[Faction] Unlocked: " + faction_info.get("name", faction_id))

func _on_faction_reputation_changed(faction_id: String, old_rep: int, new_rep: int) -> void:
    var faction_info = faction_system.get_faction_info(faction_id)
    var faction_name = faction_info.get("name", faction_id)
    var change = new_rep - old_rep
    var change_text = "+" + str(change) if change > 0 else str(change)
    hud.append_log("[Faction] " + faction_name + ": " + change_text + " (" + str(new_rep) + ")")

func _on_faction_reward_earned(faction_id: String, reward: Dictionary) -> void:
    var faction_info = faction_system.get_faction_info(faction_id)
    hud.append_log("[Reward] Earned from " + faction_info.get("name", faction_id) + ": " + reward.get("name", "Unknown"))

func _on_backstory_viewed(segment_id: String) -> void:
    hud.append_log("[Lore] Backstory segment viewed: " + segment_id)

func _on_lore_unlocked(lore_id: String) -> void:
    hud.append_log("[Lore] New lore entry unlocked: " + lore_id)

func _load_story_data(saved: Dictionary) -> void:
    """Load story progression data from save"""
    if story_progression and saved.has("story"):
        story_progression.load_story_data(saved["story"])

func _load_faction_data(saved: Dictionary) -> void:
    """Load faction system data from save"""
    if faction_system and saved.has("factions"):
        faction_system.load_faction_data(saved["factions"])

func _load_backstory_data(saved: Dictionary) -> void:
    """Load apocalypse backstory data from save"""
    if apocalypse_backstory and saved.has("backstory"):
        apocalypse_backstory.load_backstory_data(saved["backstory"])

func _load_ai_data(saved: Dictionary) -> void:
    """Load AI Overlords data from save"""
    if ai_overlords and saved.has("ai_overlords"):
        ai_overlords.load_ai_data(saved["ai_overlords"])

func _load_audio_data(saved: Dictionary) -> void:
    """Load Enhanced Audio data from save"""
    if enhanced_audio and saved.has("audio"):
        enhanced_audio.load_audio_settings(saved["audio"])

# AI Overlords event handlers
func _on_ai_commentary_triggered(ai_name: String, commentary: String) -> void:
    hud.append_log("[" + ai_name + "] " + commentary)
    # Trigger audio for AI commentary
    enhanced_audio.handle_ai_commentary(ai_name, commentary)

func _on_ai_intervention(ai_name: String, intervention_type: String) -> void:
    hud.append_log("[AI INTERVENTION] " + ai_name + " intervenes with: " + intervention_type)
    # Play dramatic audio for interventions
    enhanced_audio.handle_story_beat("ai_intervention")

func _on_ai_favor_changed(ai_name: String, old_favor: int, new_favor: int) -> void:
    var change = new_favor - old_favor
    var change_text = "+" + str(change) if change > 0 else str(change)
    hud.append_log("[AI] " + ai_name + " favor: " + change_text + " (" + str(new_favor) + ")")

# Enhanced Audio event handlers
func _on_music_track_changed(new_track: String, reason: String) -> void:
    print("Music changed to: " + new_track + " (" + reason + ")")

func _on_voice_line_played(character: String, line_id: String) -> void:
    print("Voice line played: " + character + " - " + line_id)
