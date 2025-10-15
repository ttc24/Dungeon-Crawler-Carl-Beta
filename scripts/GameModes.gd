extends Node
class_name GameModes

## New Game Plus and difficulty modes system

signal game_mode_changed(mode_id: String, difficulty: String)
signal new_game_plus_unlocked()

var current_game_mode := "normal"
var current_difficulty := "normal"
var new_game_plus_unlocked := false
var ng_plus_completions := 0

const GAME_MODES_FILE := "user://game_modes.dat"

var difficulty_modes := {
	"tourist": {
		"name": "Tourist Mode",
		"description": "For players who want to experience the story without much challenge.",
		"unlocked": true,
		"modifiers": {
			"enemy_hp_mult": 0.7,
			"enemy_dmg_mult": 0.6,
			"player_hp_mult": 1.3,
			"loot_mult": 1.5,
			"trap_chance": 0.05,
			"encounter_chance": 0.15,
			"death_penalty": 0.0
		},
		"rewards": {
			"achievement_multiplier": 0.5,
			"score_multiplier": 0.3
		}
	},
	
	"normal": {
		"name": "Normal Mode",
		"description": "The standard Dungeon Crawler Carl experience.",
		"unlocked": true,
		"modifiers": {
			"enemy_hp_mult": 1.0,
			"enemy_dmg_mult": 1.0,
			"player_hp_mult": 1.0,
			"loot_mult": 1.0,
			"trap_chance": 0.12,
			"encounter_chance": 0.25,
			"death_penalty": 0.15
		},
		"rewards": {
			"achievement_multiplier": 1.0,
			"score_multiplier": 1.0
		}
	},
	
	"hard": {
		"name": "Hard Mode",
		"description": "For experienced players seeking a greater challenge.",
		"unlocked": true,
		"modifiers": {
			"enemy_hp_mult": 1.4,
			"enemy_dmg_mult": 1.3,
			"player_hp_mult": 0.9,
			"loot_mult": 0.8,
			"trap_chance": 0.18,
			"encounter_chance": 0.35,
			"death_penalty": 0.25,
			"boss_ability_chance": 1.5
		},
		"rewards": {
			"achievement_multiplier": 1.3,
			"score_multiplier": 1.5
		}
	},
	
	"nightmare": {
		"name": "Nightmare Mode",
		"description": "Only the most skilled players will survive this brutal challenge.",
		"unlock_requirement": "complete_hard_mode",
		"unlocked": false,
		"modifiers": {
			"enemy_hp_mult": 2.0,
			"enemy_dmg_mult": 1.7,
			"player_hp_mult": 0.7,
			"loot_mult": 0.6,
			"trap_chance": 0.25,
			"encounter_chance": 0.45,
			"death_penalty": 0.4,
			"boss_ability_chance": 2.0,
			"status_effect_duration": 1.5
		},
		"rewards": {
			"achievement_multiplier": 2.0,
			"score_multiplier": 3.0,
			"unlock_rewards": ["nightmare_title", "dark_mode_ui"]
		}
	},
	
	"apocalypse": {
		"name": "Apocalypse Mode",
		"description": "The ultimate test. Death is permanent and enemies are relentless.",
		"unlock_requirement": "complete_nightmare_mode",
		"unlocked": false,
		"modifiers": {
			"enemy_hp_mult": 3.0,
			"enemy_dmg_mult": 2.5,
			"player_hp_mult": 0.5,
			"loot_mult": 0.4,
			"trap_chance": 0.35,
			"encounter_chance": 0.6,
			"death_penalty": 1.0, # Permanent death
			"boss_ability_chance": 3.0,
			"status_effect_duration": 2.0,
			"no_saves": true
		},
		"rewards": {
			"achievement_multiplier": 5.0,
			"score_multiplier": 10.0,
			"unlock_rewards": ["apocalypse_survivor", "golden_ui", "dev_mode"]
		}
	}
}

var special_game_modes := {
	"speed_run": {
		"name": "Speed Run Mode",
		"description": "Race against the clock! Complete the game as fast as possible.",
		"unlocked": true,
		"features": ["visible_timer", "simplified_animations", "no_story_delays"],
		"modifiers": {
			"animation_speed": 2.0,
			"message_speed": 3.0,
			"auto_advance_combat": true
		},
		"scoring": "time_based"
	},
	
	"daily_challenge": {
		"name": "Daily Challenge",
		"description": "A unique challenge that changes every day.",
		"unlocked": true,
		"features": ["fixed_seed", "leaderboard", "special_rewards"],
		"modifiers": {}, # Filled dynamically each day
		"scoring": "leaderboard"
	},
	
	"endless_mode": {
		"name": "Endless Mode",
		"description": "See how deep you can go! Floors continue infinitely with increasing difficulty.",
		"unlock_requirement": "complete_normal_mode",
		"unlocked": false,
		"features": ["infinite_floors", "scaling_difficulty", "special_loot"],
		"modifiers": {
			"max_floors": -1, # Infinite
			"difficulty_scaling": 0.1 # 10% increase per floor
		},
		"scoring": "depth_based"
	},
	
	"pacifist_challenge": {
		"name": "Pacifist Challenge",
		"description": "Complete the game without killing any non-boss enemies.",
		"unlock_requirement": "complete_normal_mode",
		"unlocked": false,
		"features": ["kill_tracking", "stealth_mechanics", "alternate_solutions"],
		"modifiers": {
			"kill_penalty": true,
			"stealth_bonus": 2.0
		},
		"scoring": "pacifist_rating"
	}
}

var new_game_plus_features := {
	"carry_over": {
		"gold": 0.3, # Carry over 30% of gold
		"achievements": true,
		"titles": true,
		"unlocked_modes": true
	},
	
	"bonuses": {
		"starting_level": 1, # Start at higher level based on NG+ count
		"bonus_stats": 2, # Extra stat points per NG+
		"rare_item_chance": 0.1, # 10% better rare item rates per NG+
		"merchant_discount": 0.05 # 5% better prices per NG+
	},
	
	"new_content": {
		"secret_floors": true,
		"hidden_bosses": true,
		"legendary_items": true,
		"alternate_endings": true
	}
}

func _ready() -> void:
	load_game_mode_progress()

func unlock_new_game_plus() -> void:
	if new_game_plus_unlocked:
		return
	
	new_game_plus_unlocked = true
	print("🎉 New Game Plus unlocked!")
	print("Continue your adventure with carried-over progress and new challenges!")
	
	new_game_plus_unlocked.emit()
	save_game_mode_progress()

func start_new_game_plus() -> bool:
	if not new_game_plus_unlocked:
		print("New Game Plus is not yet unlocked!")
		return false
	
	ng_plus_completions += 1
	print("Starting New Game Plus run #%d" % ng_plus_completions)
	
	# Apply NG+ bonuses
	var player_data := _create_ng_plus_character()
	Save.save_run({"floor": 1, "player": player_data, "ng_plus": ng_plus_completions})
	
	save_game_mode_progress()
	return true

func _create_ng_plus_character() -> Dictionary:
	var base_player := ModLoader.load_json("player.json")
	if typeof(base_player) != TYPE_DICTIONARY:
		base_player = {"hp": 20, "attack": 5, "defense": 2, "level": 1, "xp": 0}
	
	# Apply NG+ bonuses
	var bonuses := new_game_plus_features["bonuses"]
	var starting_level := bonuses["starting_level"] * ng_plus_completions
	var bonus_stats := bonuses["bonus_stats"] * ng_plus_completions
	
	base_player["level"] = max(1, starting_level)
	base_player["hp"] += bonus_stats
	base_player["max_hp"] = base_player["hp"]
	base_player["attack"] += bonus_stats
	base_player["defense"] += bonus_stats
	
	# Carry over some gold from previous runs
	var previous_save := Save.load_run()
	if typeof(previous_save) == TYPE_DICTIONARY:
		var previous_player := previous_save.get("player", {})
		var carry_over_rate := new_game_plus_features["carry_over"]["gold"]
		var carried_gold := int(previous_player.get("gold", 0) * carry_over_rate)
		base_player["gold"] = base_player.get("gold", 25) + carried_gold
	
	print("NG+ Character created:")
	print("  Level: %d" % base_player["level"])
	print("  HP: %d" % base_player["hp"])
	print("  Attack: %d" % base_player["attack"])
	print("  Defense: %d" % base_player["defense"])
	print("  Gold: %d" % base_player.get("gold", 0))
	
	return base_player

func set_difficulty_mode(difficulty: String) -> bool:
	if not difficulty_modes.has(difficulty):
		print("Unknown difficulty mode: " + difficulty)
		return false
	
	var mode := difficulty_modes[difficulty]
	if not mode.get("unlocked", false):
		print("Difficulty mode '%s' is not yet unlocked!" % mode["name"])
		return false
	
	current_difficulty = difficulty
	print("Difficulty set to: " + mode["name"])
	
	# Apply modifiers to game config
	_apply_difficulty_modifiers(mode["modifiers"])
	
	game_mode_changed.emit(current_game_mode, difficulty)
	save_game_mode_progress()
	return true

func set_special_mode(mode_id: String) -> bool:
	if not special_game_modes.has(mode_id):
		print("Unknown special mode: " + mode_id)
		return false
	
	var mode := special_game_modes[mode_id]
	if not mode.get("unlocked", false):
		print("Special mode '%s' is not yet unlocked!" % mode["name"])
		return false
	
	current_game_mode = mode_id
	print("Special mode set to: " + mode["name"])
	
	# Apply special mode features and modifiers
	_apply_special_mode_features(mode)
	if mode.has("modifiers"):
		_apply_difficulty_modifiers(mode["modifiers"])
	
	game_mode_changed.emit(mode_id, current_difficulty)
	save_game_mode_progress()
	return true

func _apply_difficulty_modifiers(modifiers: Dictionary) -> void:
	for key in modifiers:
		var value = modifiers[key]
		match key:
			"enemy_hp_mult":
				Config.instance._data["enemy_hp_mult"] = value
			"enemy_dmg_mult":
				Config.instance._data["enemy_dmg_mult"] = value
			"loot_mult":
				Config.instance._data["loot_mult"] = value
			"trap_chance":
				Config.instance._data["trap_chance"] = value
			"encounter_chance":
				Config.instance._data["base_encounter_chance"] = value
			"death_penalty":
				Config.instance._data["death_penalty"] = value
			_:
				Config.instance._data[key] = value

func _apply_special_mode_features(mode: Dictionary) -> void:
	var features := mode.get("features", [])
	for feature in features:
		match feature:
			"visible_timer":
				print("Timer enabled for speed run mode")
			"fixed_seed":
				print("Using daily challenge seed")
			"infinite_floors":
				Config.instance._data["max_floors"] = -1
			"kill_tracking":
				print("Pacifist mode: kill tracking enabled")

func unlock_difficulty_mode(difficulty: String) -> bool:
	if not difficulty_modes.has(difficulty):
		return false
	
	if difficulty_modes[difficulty]["unlocked"]:
		return false # Already unlocked
	
	difficulty_modes[difficulty]["unlocked"] = true
	print("🎉 Difficulty mode unlocked: " + difficulty_modes[difficulty]["name"])
	
	# Apply unlock rewards
	var rewards := difficulty_modes[difficulty].get("rewards", {})
	if rewards.has("unlock_rewards"):
		for reward in rewards["unlock_rewards"]:
			print("  Reward unlocked: " + reward)
	
	save_game_mode_progress()
	return true

func unlock_special_mode(mode_id: String) -> bool:
	if not special_game_modes.has(mode_id):
		return false
	
	if special_game_modes[mode_id]["unlocked"]:
		return false # Already unlocked
	
	special_game_modes[mode_id]["unlocked"] = true
	print("🎉 Special mode unlocked: " + special_game_modes[mode_id]["name"])
	
	save_game_mode_progress()
	return true

func check_unlock_requirements(achievement_id: String = "", completion_type: String = "") -> void:
	# Check difficulty mode unlocks
	for difficulty in difficulty_modes:
		var mode := difficulty_modes[difficulty]
		if mode["unlocked"]:
			continue
		
		var requirement := mode.get("unlock_requirement", "")
		if requirement != "" and _check_requirement(requirement, achievement_id, completion_type):
			unlock_difficulty_mode(difficulty)
	
	# Check special mode unlocks
	for mode_id in special_game_modes:
		var mode := special_game_modes[mode_id]
		if mode["unlocked"]:
			continue
		
		var requirement := mode.get("unlock_requirement", "")
		if requirement != "" and _check_requirement(requirement, achievement_id, completion_type):
			unlock_special_mode(mode_id)

func _check_requirement(requirement: String, achievement_id: String, completion_type: String) -> bool:
	match requirement:
		"complete_normal_mode":
			return completion_type == "normal_mode_complete"
		"complete_hard_mode":
			return completion_type == "hard_mode_complete"
		"complete_nightmare_mode":
			return completion_type == "nightmare_mode_complete"
		"beat_final_boss":
			return achievement_id == "the_crawler"
		_:
			return false

func get_available_difficulties() -> Array:
	var available := []
	for difficulty in difficulty_modes:
		var mode := difficulty_modes[difficulty]
		if mode["unlocked"]:
			available.append({
				"id": difficulty,
				"name": mode["name"],
				"description": mode["description"],
				"modifiers": mode["modifiers"],
				"rewards": mode["rewards"]
			})
	return available

func get_available_special_modes() -> Array:
	var available := []
	for mode_id in special_game_modes:
		var mode := special_game_modes[mode_id]
		if mode["unlocked"]:
			available.append({
				"id": mode_id,
				"name": mode["name"],
				"description": mode["description"],
				"features": mode.get("features", []),
				"scoring": mode.get("scoring", "standard")
			})
	return available

func get_current_mode_info() -> Dictionary:
	var info := {
		"game_mode": current_game_mode,
		"difficulty": current_difficulty,
		"ng_plus": ng_plus_completions > 0,
		"ng_plus_count": ng_plus_completions
	}
	
	if current_game_mode != "normal":
		info["special_mode_data"] = special_game_modes.get(current_game_mode, {})
	
	info["difficulty_data"] = difficulty_modes.get(current_difficulty, {})
	
	return info

func generate_daily_challenge() -> Dictionary:
	var seed := Time.get_date_dict_from_system()
	var daily_seed := seed.year * 10000 + seed.month * 100 + seed.day
	
	var rng := RandomNumberGenerator.new()
	rng.seed = daily_seed
	
	# Generate random modifiers for daily challenge
	var challenge_modifiers := {
		"enemy_hp_mult": rng.randf_range(0.8, 2.0),
		"enemy_dmg_mult": rng.randf_range(0.7, 1.8),
		"loot_mult": rng.randf_range(0.5, 2.0),
		"trap_chance": rng.randf_range(0.05, 0.3)
	}
	
	# Add special challenge rules
	var challenge_rules := []
	var rule_count := rng.randi_range(1, 3)
	var possible_rules := [
		"no_healing_items",
		"double_bosses", 
		"time_limit",
		"cursed_equipment",
		"fog_of_war",
		"reverse_controls"
	]
	
	for i in range(rule_count):
		var rule := possible_rules[rng.randi() % possible_rules.size()]
		if rule not in challenge_rules:
			challenge_rules.append(rule)
	
	return {
		"seed": daily_seed,
		"date": Time.get_date_string_from_system(),
		"modifiers": challenge_modifiers,
		"rules": challenge_rules,
		"description": _generate_challenge_description(challenge_rules)
	}

func _generate_challenge_description(rules: Array) -> String:
	var descriptions := {
		"no_healing_items": "Healing items are disabled",
		"double_bosses": "Each floor has two bosses",
		"time_limit": "Complete each floor within 5 minutes",
		"cursed_equipment": "All equipment has negative side effects",
		"fog_of_war": "Visibility is severely limited",
		"reverse_controls": "Movement controls are reversed"
	}
	
	var desc_parts := []
	for rule in rules:
		if descriptions.has(rule):
			desc_parts.append(descriptions[rule])
	
	return "Daily Challenge: " + ", ".join(desc_parts)

func save_game_mode_progress() -> void:
	var save_data := {
		"current_game_mode": current_game_mode,
		"current_difficulty": current_difficulty,
		"new_game_plus_unlocked": new_game_plus_unlocked,
		"ng_plus_completions": ng_plus_completions,
		"unlocked_difficulties": {},
		"unlocked_special_modes": {},
		"version": "1.0"
	}
	
	# Save unlock states
	for difficulty in difficulty_modes:
		save_data["unlocked_difficulties"][difficulty] = difficulty_modes[difficulty]["unlocked"]
	
	for mode_id in special_game_modes:
		save_data["unlocked_special_modes"][mode_id] = special_game_modes[mode_id]["unlocked"]
	
	var file := FileAccess.open(GAME_MODES_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()

func load_game_mode_progress() -> void:
	if not FileAccess.file_exists(GAME_MODES_FILE):
		return
	
	var file := FileAccess.open(GAME_MODES_FILE, FileAccess.READ)
	if file:
		var json_string := file.get_as_text()
		file.close()
		
		var json := JSON.new()
		if json.parse(json_string) == OK:
			var data := json.data
			if typeof(data) == TYPE_DICTIONARY:
				current_game_mode = data.get("current_game_mode", "normal")
				current_difficulty = data.get("current_difficulty", "normal")
				new_game_plus_unlocked = data.get("new_game_plus_unlocked", false)
				ng_plus_completions = data.get("ng_plus_completions", 0)
				
				# Restore unlock states
				var unlocked_difficulties := data.get("unlocked_difficulties", {})
				for difficulty in unlocked_difficulties:
					if difficulty_modes.has(difficulty):
						difficulty_modes[difficulty]["unlocked"] = unlocked_difficulties[difficulty]
				
				var unlocked_special := data.get("unlocked_special_modes", {})
				for mode_id in unlocked_special:
					if special_game_modes.has(mode_id):
						special_game_modes[mode_id]["unlocked"] = unlocked_special[mode_id]

func reset_all_modes() -> void:
	current_game_mode = "normal"
	current_difficulty = "normal"
	new_game_plus_unlocked = false
	ng_plus_completions = 0
	
	# Reset all unlocks except default ones
	for difficulty in difficulty_modes:
		difficulty_modes[difficulty]["unlocked"] = (difficulty in ["tourist", "normal", "hard"])
	
	for mode_id in special_game_modes:
		special_game_modes[mode_id]["unlocked"] = (mode_id in ["speed_run", "daily_challenge"])
	
	save_game_mode_progress()
	print("All game modes and progress reset!")

func print_mode_status() -> void:
	print("\n=== Game Mode Status ===")
	print("Current Mode: %s" % current_game_mode)
	print("Current Difficulty: %s" % current_difficulty)
	print("New Game Plus: %s" % ("Unlocked" if new_game_plus_unlocked else "Locked"))
	print("NG+ Completions: %d" % ng_plus_completions)
	
	print("\nDifficulty Modes:")
	for difficulty in difficulty_modes:
		var mode := difficulty_modes[difficulty]
		var status := "✓" if mode["unlocked"] else "✗"
		print("  %s %s" % [status, mode["name"]])
	
	print("\nSpecial Modes:")
	for mode_id in special_game_modes:
		var mode := special_game_modes[mode_id]
		var status := "✓" if mode["unlocked"] else "✗"
		print("  %s %s" % [status, mode["name"]])