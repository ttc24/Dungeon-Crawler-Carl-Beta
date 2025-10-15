extends RefCounted
class_name DataSchemas

## Standardized data structure schemas and validation
## Ensures consistent data formats across all JSON files

# =============================================================================
# SCHEMA DEFINITIONS
# =============================================================================

## Standard schema for floor rule modifiers
## All rule mods should follow this consistent structure
static var RULE_MOD_SCHEMA = {
	"water": {
		"type": "environmental",
		"speed_penalty": 0.0,
		"breath_turns": 0,
		"damage_per_turn": 0
	},
	"moving_walls": {
		"type": "mechanical",
		"enabled": false,
		"movement_interval": 5,
		"warning_turns": 1
	},
	"merchant_hub": {
		"type": "special_room",
		"enabled": false,
		"discount_rate": 0.0,
		"special_items": []
	},
	"mirror_shadows": {
		"type": "visual_effect",
		"enabled": false,
		"confusion_chance": 0.0,
		"duration": 3
	},
	"noise_meter": {
		"type": "stealth_system",
		"enabled": false,
		"threshold": 5,
		"penalty_per_level": 0.1
	},
	"faction_choice": {
		"type": "progression",
		"enabled": false,
		"options": [],
		"rewards": {}
	},
	"traps": {
		"type": "hazard",
		"enabled": false,
		"spawn_chance": 0.0,
		"damage_range": [1, 3]
	}
}

## Schema for floor objectives
static var OBJECTIVE_SCHEMA = {
	"type": "",  # "boss", "collect", "survive", "reach"
	"target": "",  # specific target (boss name, item, etc.)
	"quantity": 1,  # for collect-type objectives
	"time_limit": -1  # -1 for no time limit
}

## Schema for room spawn data
static var SPAWN_SCHEMA = {
	"position": [0, 0],
	"type": "",  # "enemy", "item", "npc"
	"id": "",
	"properties": {}
}

# =============================================================================
# VALIDATION FUNCTIONS
# =============================================================================

## Validate and normalize rule modifiers to standard format
static func validate_rule_mods(rule_mods: Dictionary) -> Dictionary:
	var normalized = {}
	
	for rule_name in rule_mods:
		var rule_data = rule_mods[rule_name]
		
		if RULE_MOD_SCHEMA.has(rule_name):
			var schema = RULE_MOD_SCHEMA[rule_name].duplicate(true)
			
			# Handle legacy boolean format (convert to new structure)
			if typeof(rule_data) == TYPE_BOOL:
				schema["enabled"] = rule_data
				normalized[rule_name] = schema
			elif typeof(rule_data) == TYPE_DICTIONARY:
				# Merge with schema defaults
				for key in schema:
					if rule_data.has(key):
						schema[key] = rule_data[key]
				normalized[rule_name] = schema
			else:
				push_warning("Invalid rule mod format for '%s', using defaults" % rule_name)
				normalized[rule_name] = schema
		else:
			push_warning("Unknown rule mod '%s', skipping" % rule_name)
	
	return normalized

## Validate floor objective data
static func validate_objective(objective: Dictionary) -> Dictionary:
	var validated = OBJECTIVE_SCHEMA.duplicate()
	
	# Required fields
	if not objective.has("type") or objective["type"] == "":
		push_error("Floor objective missing required 'type' field")
		validated["type"] = "boss"  # default fallback
	else:
		validated["type"] = objective["type"]
	
	# Optional fields with defaults
	validated["target"] = objective.get("target", "")
	validated["quantity"] = objective.get("quantity", 1)
	validated["time_limit"] = objective.get("time_limit", -1)
	
	return validated

## Validate spawn data array
static func validate_spawns(spawns: Array) -> Array:
	var validated = []
	
	for spawn_data in spawns:
		if typeof(spawn_data) != TYPE_DICTIONARY:
			push_warning("Invalid spawn data format, skipping")
			continue
		
		var validated_spawn = SPAWN_SCHEMA.duplicate()
		
		# Validate position
		var pos = spawn_data.get("position", [0, 0])
		if typeof(pos) == TYPE_ARRAY and pos.size() == 2:
			validated_spawn["position"] = pos
		else:
			push_warning("Invalid spawn position format, using [0, 0]")
			validated_spawn["position"] = [0, 0]
		
		# Validate other fields
		validated_spawn["type"] = spawn_data.get("type", "")
		validated_spawn["id"] = spawn_data.get("id", "")
		validated_spawn["properties"] = spawn_data.get("properties", {})
		
		validated.append(validated_spawn)
	
	return validated

## Validate boss room position
static func validate_boss_room(boss_room: Variant, width: int, height: int) -> Vector2i:
	var default_pos = Vector2i(width - 2, height - 2)
	
	if typeof(boss_room) == TYPE_ARRAY and boss_room.size() == 2:
		var x = boss_room[0]
		var y = boss_room[1]
		
		if typeof(x) == TYPE_INT and typeof(y) == TYPE_INT:
			var pos = Vector2i(x, y)
			if GameConstants.is_valid_coordinate(pos.x, pos.y, width, height):
				return pos
			else:
				push_warning("Boss room position [%d, %d] out of bounds, using default" % [x, y])
		else:
			push_warning("Boss room coordinates are not integers, using default")
	else:
		push_warning("Invalid boss room format, using default position")
	
	return default_pos

# =============================================================================
# COMPLETE FLOOR DATA VALIDATION
# =============================================================================

## Validate and normalize complete floor data
static func validate_floor_data(floor_data: Dictionary, width: int, height: int) -> Dictionary:
	var validated = {
		"id": floor_data.get("id", "unknown"),
		"name": floor_data.get("name", "Unnamed Floor"),
		"map": floor_data.get("map", []),
		"rule_mods": {},
		"objective": {},
		"boss_room": Vector2i(width - 2, height - 2),
		"spawns": [],
		"ui": floor_data.get("ui", {}),
		"hooks": floor_data.get("hooks", [])
	}
	
	# Validate rule mods
	if floor_data.has("rule_mods"):
		validated["rule_mods"] = validate_rule_mods(floor_data["rule_mods"])
	
	# Validate objective
	if floor_data.has("objective"):
		validated["objective"] = validate_objective(floor_data["objective"])
	
	# Validate boss room
	if floor_data.has("boss_room"):
		validated["boss_room"] = validate_boss_room(floor_data["boss_room"], width, height)
	
	# Validate spawns
	if floor_data.has("spawns"):
		validated["spawns"] = validate_spawns(floor_data["spawns"])
	
	return validated

# =============================================================================
# NEW FORMAT VALIDATION FUNCTIONS
# =============================================================================

## Validate new structured enemy format
static func validate_enemy_data(enemy_data: Dictionary) -> bool:
	if not enemy_data.has("name") or enemy_data["name"] == "":
		push_error("Enemy missing required 'name' field")
		return false
	
	var stats = enemy_data.get("stats", {})
	if typeof(stats) != TYPE_DICTIONARY:
		push_warning("Enemy '%s' has invalid stats format" % enemy_data["name"])
		return false
	
	# Validate required stat fields
	var required_stats := ["hp_min", "hp_max", "attack_min", "attack_max", "defense"]
	for stat in required_stats:
		if not stats.has(stat) or typeof(stats[stat]) != TYPE_INT:
			push_warning("Enemy '%s' missing or invalid stat: %s" % [enemy_data["name"], stat])
			return false
	
	return true

## Validate new structured boss format
static func validate_boss_data(boss_data: Dictionary) -> bool:
	if not boss_data.has("name") or boss_data["name"] == "":
		push_error("Boss missing required 'name' field")
		return false
	
	var stats = boss_data.get("stats", {})
	if typeof(stats) != TYPE_DICTIONARY:
		push_warning("Boss '%s' has invalid stats format" % boss_data["name"])
		return false
	
	# Validate required stat fields for bosses
	var required_stats := ["hp", "attack", "defense", "gold_reward"]
	for stat in required_stats:
		if not stats.has(stat) or typeof(stats[stat]) != TYPE_INT:
			push_warning("Boss '%s' missing or invalid stat: %s" % [boss_data["name"], stat])
			return false
	
	return true

## Validate new structured floors format
static func validate_floors_data(floors_data: Dictionary) -> bool:
	if not floors_data.has("floors"):
		push_error("Floors data missing 'floors' field")
		return false
	
	var floors = floors_data["floors"]
	if typeof(floors) != TYPE_DICTIONARY:
		push_error("Floors field must be a dictionary")
		return false
	
	for floor_key in floors:
		var floor_data = floors[floor_key]
		if typeof(floor_data) != TYPE_DICTIONARY:
			push_warning("Invalid floor data format for floor: %s" % floor_key)
			continue
		
		# Validate required floor fields
		if not floor_data.has("name") or floor_data["name"] == "":
			push_warning("Floor %s missing name" % floor_key)
		
		var size = floor_data.get("size", {})
		if typeof(size) != TYPE_DICTIONARY or not size.has("width") or not size.has("height"):
			push_warning("Floor %s missing or invalid size definition" % floor_key)
	
	return true

## Validate complete JSON file with new schema format
static func validate_json_schema(data: Dictionary, expected_type: String) -> bool:
	if not data.has("$schema"):
		push_warning("JSON file missing $schema field")
		# Don't fail validation - just warn
	
	if not data.has("version"):
		push_warning("JSON file missing version field")
	
	match expected_type:
		"enemies":
			if not data.has("enemies") or typeof(data["enemies"]) != TYPE_ARRAY:
				push_error("Invalid enemies JSON structure")
				return false
			for enemy in data["enemies"]:
				if typeof(enemy) == TYPE_DICTIONARY:
					if not validate_enemy_data(enemy):
						return false
		"bosses":
			if not data.has("bosses") or typeof(data["bosses"]) != TYPE_ARRAY:
				push_error("Invalid bosses JSON structure")
				return false
			for boss in data["bosses"]:
				if typeof(boss) == TYPE_DICTIONARY:
					if not validate_boss_data(boss):
						return false
		"floors":
			if not validate_floors_data(data):
				return false
		_:
			push_warning("Unknown schema validation type: %s" % expected_type)
	
	return true

# =============================================================================
# UTILITY FUNCTIONS
# =============================================================================

## Check if a rule mod is enabled
static func is_rule_enabled(rule_mods: Dictionary, rule_name: String) -> bool:
	if not rule_mods.has(rule_name):
		return false
	
	var rule_data = rule_mods[rule_name]
	if typeof(rule_data) == TYPE_DICTIONARY:
		return rule_data.get("enabled", false)
	
	# Legacy boolean support
	return bool(rule_data)

## Get rule mod property with default
static func get_rule_property(rule_mods: Dictionary, rule_name: String, property: String, default_value: Variant) -> Variant:
	if not rule_mods.has(rule_name):
		return default_value
	
	var rule_data = rule_mods[rule_name]
	if typeof(rule_data) != TYPE_DICTIONARY:
		return default_value
	
	return rule_data.get(property, default_value)