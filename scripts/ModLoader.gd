extends Node
class_name ModLoader

static var mod_cache: Dictionary = {}

func _ready() -> void:
    _scan_mods()

func _scan_mods() -> void:
    mod_cache.clear()
    var core_files: Array = []
    var data_dir := DirAccess.open("res://data")
    if data_dir:
        data_dir.list_dir_begin()
        var core := data_dir.get_next()
        while core != "":
            if core.to_lower().ends_with(".json"):
                core_files.append(core)
            core = data_dir.get_next()
        data_dir.list_dir_end()
    var dir := DirAccess.open("res://mods")
    if dir:
        dir.list_dir_begin()
        var name := dir.get_next()
        while name != "":
            if name.to_lower().ends_with(".json") and core_files.has(name):
                var file := FileAccess.open("res://mods/" + name, FileAccess.READ)
                if file:
                    var parsed = JSON.parse_string(file.get_as_text())
                    if typeof(parsed) in [TYPE_DICTIONARY, TYPE_ARRAY]:
                        mod_cache[name] = parsed
                    file.close()
            name = dir.get_next()
        dir.list_dir_end()

static func load_json(name: String) -> Variant:
    var base_path := "res://data/" + name
    var new_path := ""
    var base_data: Variant = {}
    
    # Check if this is a structured format file
    if FileAccess.file_exists(base_path):
        var file := FileAccess.open(base_path, FileAccess.READ)
        if file:
            var parsed_data = JSON.parse_string(file.get_as_text())
            file.close()
            
            # Check if it's a new structured format (has $schema and version fields)
            if typeof(parsed_data) == TYPE_DICTIONARY and parsed_data.has("$schema") and parsed_data.has("version"):
                # This is a structured format file
                var schema_type = name.replace(".json", "")
                if DataSchemas.validate_json_schema(parsed_data, schema_type):
                    print("[ModLoader] Using structured format with schema validation: " + name)
                    # Extract the relevant data from structured format
                    base_data = _extract_data_from_structured_format(parsed_data, name)
                    if base_data == null:
                        print("[ModLoader] Failed to extract data from structured format: " + name)
                        base_data = parsed_data  # Use raw data as fallback
                else:
                    print("[ModLoader] Schema validation failed for " + name + ", using raw data")
                    base_data = parsed_data
            else:
                # This is legacy format
                print("[ModLoader] Using legacy format: " + name)
                base_data = parsed_data
    else:
        print("[ModLoader] No data file found for: " + name)
        return {}
            print("[ModLoader] No data file found for: " + name)
            return {}
    
    # Apply mod overrides
    if mod_cache.has(name):
        var mod_data = mod_cache[name]
        if typeof(base_data) == TYPE_DICTIONARY and typeof(mod_data) == TYPE_DICTIONARY:
            for key in mod_data.keys():
                base_data[key] = mod_data[key]
        elif typeof(base_data) == TYPE_ARRAY and typeof(mod_data) == TYPE_ARRAY:
            base_data += mod_data
        else:
            base_data = mod_data
    
    return base_data

## Extract data from new structured JSON format and convert to legacy format
static func _extract_data_from_structured_format(structured_data: Variant, original_filename: String) -> Variant:
    if typeof(structured_data) != TYPE_DICTIONARY:
        return null
    
    var data := structured_data as Dictionary
    
    match original_filename:
        "enemies.json":
            return _convert_enemies_to_legacy(data)
        "bosses.json":
            return _convert_bosses_to_legacy(data)
        "floors.json":
            return _convert_floors_to_legacy(data)
        _:
            return null

## Convert new enemies format to legacy array format
static func _convert_enemies_to_legacy(data: Dictionary) -> Array:
    var enemies := data.get("enemies", [])
    if typeof(enemies) != TYPE_ARRAY:
        return []
    
    var legacy_enemies := []
    for enemy in enemies:
        if typeof(enemy) != TYPE_DICTIONARY:
            continue
        
        var enemy_dict := enemy as Dictionary
        var stats := enemy_dict.get("stats", {})
        
        # Convert new stats format to legacy array format [hp_min, hp_max, attack_min, attack_max, defense]
        var legacy_stats := []
        if typeof(stats) == TYPE_DICTIONARY:
            legacy_stats = [
                stats.get("hp_min", 50),
                stats.get("hp_max", 80), 
                stats.get("attack_min", 5),
                stats.get("attack_max", 10),
                stats.get("defense", 2)
            ]
        else:
            legacy_stats = [50, 80, 5, 10, 2]  # Default values
        
        # Convert AI behavior to legacy format
        var ai_behavior := enemy_dict.get("ai_behavior", {})
        var legacy_ai := {}
        if typeof(ai_behavior) == TYPE_DICTIONARY:
            legacy_ai = ai_behavior
        
        # Convert abilities array to single ability (take first one for backward compatibility)
        var abilities := enemy_dict.get("abilities", [])
        var ability := ""
        if typeof(abilities) == TYPE_ARRAY and abilities.size() > 0:
            ability = abilities[0]
        
        var legacy_enemy := {
            "name": enemy_dict.get("name", "Unknown"),
            "stats": legacy_stats,
            "ai": legacy_ai,
            "traits": enemy_dict.get("traits", []),
            "ability": ability
        }
        
        legacy_enemies.append(legacy_enemy)
    
    return legacy_enemies

## Convert new bosses format to legacy array format
static func _convert_bosses_to_legacy(data: Dictionary) -> Array:
    var bosses := data.get("bosses", [])
    if typeof(bosses) != TYPE_ARRAY:
        return []
    
    var legacy_bosses := []
    for boss in bosses:
        if typeof(boss) != TYPE_DICTIONARY:
            continue
        
        var boss_dict := boss as Dictionary
        var stats := boss_dict.get("stats", {})
        
        # Convert new stats format to legacy array format [hp, attack, defense, gold_reward]
        var legacy_stats := []
        if typeof(stats) == TYPE_DICTIONARY:
            legacy_stats = [
                stats.get("hp", 100),
                stats.get("attack", 15),
                stats.get("defense", 5),
                stats.get("gold_reward", 50)
            ]
        else:
            legacy_stats = [100, 15, 5, 50]  # Default values
        
        # Convert AI behavior
        var ai_behavior := boss_dict.get("ai_behavior", {})
        var legacy_ai := {}
        if typeof(ai_behavior) == TYPE_DICTIONARY:
            legacy_ai = ai_behavior
        
        # Convert abilities array to single ability (take first one for backward compatibility)
        var abilities := boss_dict.get("abilities", [])
        var ability := ""
        if typeof(abilities) == TYPE_ARRAY and abilities.size() > 0:
            ability = abilities[0]
        
        var legacy_boss := {
            "name": boss_dict.get("name", "Unknown Boss"),
            "stats": legacy_stats,
            "ai": legacy_ai,
            "traits": boss_dict.get("traits", []),
            "ability": ability,
            "loot": boss_dict.get("loot", [])
        }
        
        legacy_bosses.append(legacy_boss)
    
    return legacy_bosses

## Convert new floors format to legacy format  
static func _convert_floors_to_legacy(data: Dictionary) -> Dictionary:
    var floors := data.get("floors", {})
    if typeof(floors) != TYPE_DICTIONARY:
        return {}
    
    var legacy_floors := {}
    for floor_key in floors:
        var floor_data := floors[floor_key]
        if typeof(floor_data) != TYPE_DICTIONARY:
            continue
        
        var floor_dict := floor_data as Dictionary
        var size := floor_dict.get("size", {})
        var enemies := floor_dict.get("enemies", {})
        var special_rooms := floor_dict.get("special_rooms", {})
        var modifiers := floor_dict.get("modifiers", {})
        
        # Convert new format to legacy format
        var legacy_floor := {
            "size": [size.get("width", 10), size.get("height", 10)],
            "enemies": [],
            "bosses": floor_dict.get("bosses", []),
            "places": {
                "Trap": special_rooms.get("trap", 0),
                "Treasure": special_rooms.get("treasure", 0),
                "Enchantment": special_rooms.get("enchantment", 0),
                "Sanctuary": special_rooms.get("sanctuary", 0),
                "Blacksmith": special_rooms.get("blacksmith", 0)
            },
            "fountain_rate": modifiers.get("fountain_rate", 1.0),
            "cache_rate": modifiers.get("cache_rate", 1.0)
        }
        
        # Combine all enemy types into single array for legacy compatibility
        if typeof(enemies) == TYPE_DICTIONARY:
            var all_enemies := []
            all_enemies += enemies.get("common", [])
            all_enemies += enemies.get("uncommon", [])
            all_enemies += enemies.get("rare", [])
            legacy_floor["enemies"] = all_enemies
        
        legacy_floors[floor_key] = legacy_floor
    
    return legacy_floors
