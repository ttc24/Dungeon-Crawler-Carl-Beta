extends Node
class_name Achievements

## Achievement system with progression tracking and unlocks

signal achievement_unlocked(achievement_id: String, achievement_data: Dictionary)
signal progress_updated(achievement_id: String, current: int, required: int)

var unlocked_achievements := {}
var achievement_progress := {}
var statistics := {
	"total_playtime": 0.0,
	"floors_completed": 0,
	"highest_floor": 0,
	"enemies_defeated": 0,
	"bosses_defeated": 0,
	"deaths": 0,
	"items_collected": 0,
	"gold_earned": 0,
	"gold_spent": 0,
	"merchants_encountered": 0,
	"traps_triggered": 0,
	"damage_dealt": 0,
	"damage_taken": 0,
	"potions_used": 0,
	"level_ups": 0,
	"perfect_floors": 0,  # Floors completed without taking damage
	"speedrun_best": 999999.0,  # Best time to complete game
}

const ACHIEVEMENTS_FILE := "user://achievements.dat"
const STATS_FILE := "user://statistics.dat"

var achievement_definitions := {
	# Story Achievements
	"first_steps": {
		"name": "First Steps",
		"description": "Complete Floor 1",
		"icon": "floor_1",
		"type": "story",
		"requirement": {"stat": "floors_completed", "value": 1},
		"reward": {"gold": 50}
	},
	"halfway_there": {
		"name": "Halfway There", 
		"description": "Reach Floor 9",
		"icon": "floor_9",
		"type": "story",
		"requirement": {"stat": "highest_floor", "value": 9},
		"reward": {"gold": 200}
	},
	"dungeon_master": {
		"name": "Dungeon Master",
		"description": "Complete all 18 floors",
		"icon": "victory",
		"type": "story",
		"requirement": {"stat": "highest_floor", "value": 18},
		"reward": {"title": "Dungeon Master", "gold": 1000}
	},
	
	# Combat Achievements  
	"first_blood": {
		"name": "First Blood",
		"description": "Defeat your first enemy",
		"icon": "sword",
		"type": "combat",
		"requirement": {"stat": "enemies_defeated", "value": 1},
		"reward": {"gold": 25}
	},
	"giant_slayer": {
		"name": "Giant Slayer",
		"description": "Defeat 100 enemies",
		"icon": "skull",
		"type": "combat",
		"requirement": {"stat": "enemies_defeated", "value": 100},
		"reward": {"title": "Giant Slayer", "gold": 300}
	},
	"boss_hunter": {
		"name": "Boss Hunter",
		"description": "Defeat 10 bosses",
		"icon": "boss_skull",
		"type": "combat",
		"requirement": {"stat": "bosses_defeated", "value": 10},
		"reward": {"title": "Boss Hunter", "gold": 500}
	},
	"untouchable": {
		"name": "Untouchable",
		"description": "Complete 3 floors without taking damage",
		"icon": "shield",
		"type": "combat",
		"requirement": {"stat": "perfect_floors", "value": 3},
		"reward": {"title": "Untouchable", "gold": 400}
	},
	
	# Collection Achievements
	"collector": {
		"name": "Collector",
		"description": "Collect 50 items",
		"icon": "chest",
		"type": "collection",
		"requirement": {"stat": "items_collected", "value": 50},
		"reward": {"gold": 150}
	},
	"hoarder": {
		"name": "Hoarder", 
		"description": "Collect 200 items",
		"icon": "treasure",
		"type": "collection",
		"requirement": {"stat": "items_collected", "value": 200},
		"reward": {"title": "Hoarder", "gold": 300}
	},
	"merchant_friend": {
		"name": "Merchant's Friend",
		"description": "Trade with 20 merchants",
		"icon": "merchant",
		"type": "collection",
		"requirement": {"stat": "merchants_encountered", "value": 20},
		"reward": {"perk": "merchant_discount", "gold": 250}
	},
	
	# Survival Achievements
	"survivor": {
		"name": "Survivor",
		"description": "Play for 2 hours total",
		"icon": "clock",
		"type": "survival",
		"requirement": {"stat": "total_playtime", "value": 7200.0}, # 2 hours in seconds
		"reward": {"gold": 100}
	},
	"iron_will": {
		"name": "Iron Will",
		"description": "Survive after being reduced to 1 HP",
		"icon": "heart",
		"type": "survival",
		"requirement": {"special": "survive_1_hp"},
		"reward": {"title": "Iron Will", "gold": 200}
	},
	"trap_dodger": {
		"name": "Trap Dodger",
		"description": "Trigger 25 traps and survive",
		"icon": "trap",
		"type": "survival", 
		"requirement": {"stat": "traps_triggered", "value": 25},
		"reward": {"perk": "trap_sense", "gold": 180}
	},
	
	# Skill Achievements
	"speed_runner": {
		"name": "Speed Runner",
		"description": "Complete the game in under 1 hour",
		"icon": "lightning",
		"type": "skill",
		"requirement": {"special": "speedrun_1hour"},
		"reward": {"title": "Speed Runner", "gold": 500}
	},
	"pacifist": {
		"name": "Pacifist",
		"description": "Complete Floor 1 without killing any non-boss enemies",
		"icon": "peace",
		"type": "skill",
		"requirement": {"special": "pacifist_run"},
		"reward": {"title": "Pacifist", "gold": 300}
	},
	"level_master": {
		"name": "Level Master",
		"description": "Reach level 10",
		"icon": "star",
		"type": "skill", 
		"requirement": {"stat": "level_ups", "value": 9}, # 9 level-ups to reach level 10
		"reward": {"title": "Level Master", "gold": 350}
	},
	
	# Hidden/Special Achievements
	"the_crawler": {
		"name": "The Crawler",
		"description": "Become one with the dungeon",
		"icon": "crawler",
		"type": "hidden",
		"requirement": {"special": "final_boss_victory"},
		"reward": {"title": "The Crawler", "unlock": "new_game_plus"}
	},
	"death_defier": {
		"name": "Death Defier",
		"description": "Die 10 times but keep playing",
		"icon": "skull_crown",
		"type": "hidden",
		"requirement": {"stat": "deaths", "value": 10},
		"reward": {"title": "Death Defier", "perk": "death_resistance"}
	}
}

func _ready() -> void:
	load_achievements()
	load_statistics()

func save_achievements() -> void:
	var save_data := {
		"unlocked": unlocked_achievements,
		"progress": achievement_progress,
		"version": "1.0"
	}
	
	var file := FileAccess.open(ACHIEVEMENTS_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()

func load_achievements() -> void:
	if not FileAccess.file_exists(ACHIEVEMENTS_FILE):
		return
	
	var file := FileAccess.open(ACHIEVEMENTS_FILE, FileAccess.READ)
	if file:
		var json_string := file.get_as_text()
		file.close()
		
		var json := JSON.new()
		if json.parse(json_string) == OK:
			var data := json.data
			if typeof(data) == TYPE_DICTIONARY:
				unlocked_achievements = data.get("unlocked", {})
				achievement_progress = data.get("progress", {})

func save_statistics() -> void:
	var file := FileAccess.open(STATS_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(statistics))
		file.close()

func load_statistics() -> void:
	if not FileAccess.file_exists(STATS_FILE):
		return
	
	var file := FileAccess.open(STATS_FILE, FileAccess.READ)
	if file:
		var json_string := file.get_as_text()
		file.close()
		
		var json := JSON.new()
		if json.parse(json_string) == OK:
			var data := json.data
			if typeof(data) == TYPE_DICTIONARY:
				# Merge loaded stats with defaults
				for key in data:
					if statistics.has(key):
						statistics[key] = data[key]

func update_statistic(stat_name: String, value: Variant, operation: String = "add") -> void:
	if not statistics.has(stat_name):
		print("Warning: Unknown statistic: " + stat_name)
		return
	
	match operation:
		"add":
			statistics[stat_name] += value
		"set":
			statistics[stat_name] = value
		"max":
			statistics[stat_name] = max(statistics[stat_name], value)
		"min":
			statistics[stat_name] = min(statistics[stat_name], value)
	
	# Check for achievement progress after updating stats
	_check_achievement_progress()
	save_statistics()

func record_event(event_type: String, data: Dictionary = {}) -> void:
	match event_type:
		"enemy_defeated":
			update_statistic("enemies_defeated", 1)
			update_statistic("damage_dealt", data.get("damage", 0))
		
		"boss_defeated":
			update_statistic("bosses_defeated", 1)
			update_statistic("enemies_defeated", 1)
			update_statistic("damage_dealt", data.get("damage", 0))
		
		"floor_completed":
			var floor := data.get("floor", 0)
			update_statistic("floors_completed", 1)
			update_statistic("highest_floor", floor, "max")
			
			if data.get("no_damage", false):
				update_statistic("perfect_floors", 1)
		
		"player_death":
			update_statistic("deaths", 1)
		
		"item_collected":
			update_statistic("items_collected", 1)
		
		"gold_earned":
			update_statistic("gold_earned", data.get("amount", 0))
		
		"gold_spent":
			update_statistic("gold_spent", data.get("amount", 0))
		
		"merchant_encountered":
			update_statistic("merchants_encountered", 1)
		
		"trap_triggered":
			update_statistic("traps_triggered", 1)
		
		"damage_taken":
			update_statistic("damage_taken", data.get("amount", 0))
			
			# Check for special "survive at 1 HP" achievement
			if data.get("final_hp", 0) == 1:
				unlock_achievement("iron_will")
		
		"potion_used":
			update_statistic("potions_used", 1)
		
		"level_up":
			update_statistic("level_ups", 1)
		
		"game_completed":
			var time := data.get("completion_time", 999999.0)
			update_statistic("speedrun_best", time, "min")
			
			# Check speedrun achievement
			if time < 3600.0: # 1 hour
				unlock_achievement("speed_runner")
			
			# Final boss achievement
			unlock_achievement("the_crawler")
		
		"playtime_update":
			update_statistic("total_playtime", data.get("delta", 0))

func _check_achievement_progress() -> void:
	for achievement_id in achievement_definitions:
		if is_achievement_unlocked(achievement_id):
			continue
		
		var achievement := achievement_definitions[achievement_id]
		var requirement := achievement.get("requirement", {})
		
		if requirement.has("stat"):
			var stat_name := requirement["stat"]
			var required_value := requirement["value"]
			var current_value = statistics.get(stat_name, 0)
			
			# Update progress tracking
			achievement_progress[achievement_id] = {
				"current": current_value,
				"required": required_value,
				"progress": float(current_value) / float(required_value)
			}
			
			progress_updated.emit(achievement_id, current_value, required_value)
			
			# Check if achievement should be unlocked
			if current_value >= required_value:
				unlock_achievement(achievement_id)

func unlock_achievement(achievement_id: String) -> bool:
	if is_achievement_unlocked(achievement_id):
		return false
	
	if not achievement_definitions.has(achievement_id):
		print("Warning: Unknown achievement: " + achievement_id)
		return false
	
	var achievement := achievement_definitions[achievement_id]
	
	# Mark as unlocked
	unlocked_achievements[achievement_id] = {
		"unlocked_at": Time.get_unix_time_from_system(),
		"timestamp": Time.get_datetime_string_from_system()
	}
	
	# Apply rewards
	_apply_achievement_reward(achievement.get("reward", {}))
	
	# Emit signal for UI/notifications
	achievement_unlocked.emit(achievement_id, achievement)
	
	print("🏆 Achievement Unlocked: " + achievement["name"])
	print("   " + achievement["description"])
	
	save_achievements()
	return true

func _apply_achievement_reward(reward: Dictionary) -> void:
	if reward.has("gold"):
		print("  Reward: " + str(reward["gold"]) + " gold")
	if reward.has("title"):
		print("  Title Unlocked: " + reward["title"])
	if reward.has("perk"):
		print("  Perk Unlocked: " + reward["perk"])
	if reward.has("unlock"):
		print("  Feature Unlocked: " + reward["unlock"])

func is_achievement_unlocked(achievement_id: String) -> bool:
	return unlocked_achievements.has(achievement_id)

func get_achievement_progress(achievement_id: String) -> Dictionary:
	return achievement_progress.get(achievement_id, {"current": 0, "required": 1, "progress": 0.0})

func get_unlocked_achievements() -> Array:
	var unlocked := []
	for achievement_id in unlocked_achievements:
		if achievement_definitions.has(achievement_id):
			var achievement := achievement_definitions[achievement_id].duplicate()
			achievement["id"] = achievement_id
			achievement["unlock_data"] = unlocked_achievements[achievement_id]
			unlocked.append(achievement)
	return unlocked

func get_locked_achievements() -> Array:
	var locked := []
	for achievement_id in achievement_definitions:
		if not is_achievement_unlocked(achievement_id):
			var achievement := achievement_definitions[achievement_id].duplicate()
			achievement["id"] = achievement_id
			achievement["progress"] = get_achievement_progress(achievement_id)
			locked.append(achievement)
	return locked

func get_achievements_by_type(type: String) -> Array:
	var filtered := []
	for achievement_id in achievement_definitions:
		var achievement := achievement_definitions[achievement_id]
		if achievement.get("type", "") == type:
			var ach := achievement.duplicate()
			ach["id"] = achievement_id
			ach["unlocked"] = is_achievement_unlocked(achievement_id)
			if not ach["unlocked"]:
				ach["progress"] = get_achievement_progress(achievement_id)
			filtered.append(ach)
	return filtered

func get_completion_percentage() -> float:
	var total := achievement_definitions.size()
	var unlocked := unlocked_achievements.size()
	return float(unlocked) / float(total) * 100.0

func get_statistics_summary() -> Dictionary:
	var summary := statistics.duplicate()
	
	# Add calculated stats
	if statistics.enemies_defeated > 0:
		summary["avg_damage_per_enemy"] = statistics.damage_dealt / statistics.enemies_defeated
	
	if statistics.floors_completed > 0:
		summary["avg_items_per_floor"] = statistics.items_collected / statistics.floors_completed
	
	if statistics.total_playtime > 0:
		summary["enemies_per_minute"] = statistics.enemies_defeated / (statistics.total_playtime / 60.0)
	
	return summary

func reset_all_achievements() -> void:
	unlocked_achievements.clear()
	achievement_progress.clear()
	
	# Reset statistics but keep playtime
	var preserved_playtime := statistics.total_playtime
	statistics = {
		"total_playtime": preserved_playtime,
		"floors_completed": 0,
		"highest_floor": 0,
		"enemies_defeated": 0,
		"bosses_defeated": 0,
		"deaths": 0,
		"items_collected": 0,
		"gold_earned": 0,
		"gold_spent": 0,
		"merchants_encountered": 0,
		"traps_triggered": 0,
		"damage_dealt": 0,
		"damage_taken": 0,
		"potions_used": 0,
		"level_ups": 0,
		"perfect_floors": 0,
		"speedrun_best": 999999.0,
	}
	
	save_achievements()
	save_statistics()
	print("All achievements and statistics reset!")

# Helper functions for integration with game systems
func on_combat_victory(player_data: Dictionary, enemy_data: Dictionary, combat_log: Array) -> void:
	var damage_dealt := 0
	for log_line in combat_log:
		if "Player hits" in log_line:
			var regex := RegEx.new()
			regex.compile("for (\\d+)")
			var result := regex.search(log_line)
			if result:
				damage_dealt += int(result.get_string(1))
	
	if enemy_data.has("name") and "Boss" in enemy_data["name"]:
		record_event("boss_defeated", {"damage": damage_dealt})
	else:
		record_event("enemy_defeated", {"damage": damage_dealt})

func on_floor_completed(floor: int, no_damage_taken: bool) -> void:
	record_event("floor_completed", {"floor": floor, "no_damage": no_damage_taken})

func on_item_obtained(item: Dictionary) -> void:
	record_event("item_collected")

func on_merchant_trade(transaction_type: String, amount: int) -> void:
	record_event("merchant_encountered")
	if transaction_type == "buy":
		record_event("gold_spent", {"amount": amount})
	else:
		record_event("gold_earned", {"amount": amount})

# Debug functions
func unlock_all_achievements() -> void:
	for achievement_id in achievement_definitions:
		unlock_achievement(achievement_id)

func print_achievement_status() -> void:
	print("\n=== Achievement Status ===")
	print("Completion: %.1f%% (%d/%d)" % [get_completion_percentage(), unlocked_achievements.size(), achievement_definitions.size()])
	
	var types := ["story", "combat", "collection", "survival", "skill", "hidden"]
	for type in types:
		var achievements := get_achievements_by_type(type)
		var unlocked_count := 0
		for ach in achievements:
			if ach.unlocked:
				unlocked_count += 1
		print("%s: %d/%d" % [type.capitalize(), unlocked_count, achievements.size()])