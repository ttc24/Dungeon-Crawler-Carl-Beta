extends Node
class_name Tutorial

## Comprehensive tutorial system for new players

signal tutorial_step_completed(step_id: String)
signal tutorial_completed()
signal hint_shown(hint_text: String)

var is_tutorial_active := false
var current_step := ""
var completed_steps := []
var tutorial_data := {}
var hint_system_enabled := true

const TUTORIAL_SAVE_FILE := "user://tutorial_progress.dat"

var tutorial_steps := {
	"welcome": {
		"title": "Welcome to Dungeon Crawler Carl!",
		"description": "Let's learn the basics of dungeon crawling.",
		"instructions": "This tutorial will teach you everything you need to survive the depths.",
		"type": "info",
		"auto_advance": true,
		"delay": 3.0
	},
	
	"movement": {
		"title": "Movement Basics",
		"description": "Use WASD or Arrow Keys to move around the dungeon.",
		"instructions": "Try moving in any direction to continue.",
		"type": "input_required",
		"required_input": "movement",
		"hint": "Press W, A, S, or D to move your character."
	},
	
	"rooms": {
		"title": "Room Types",
		"description": "Different rooms have different purposes and dangers.",
		"instructions": "You'll encounter floor tiles, walls, and special rooms like merchants and treasure chambers.",
		"type": "info",
		"auto_advance": true,
		"delay": 4.0
	},
	
	"combat_intro": {
		"title": "Combat System",
		"description": "Combat is turn-based. You and enemies take turns attacking.",
		"instructions": "When you encounter an enemy, combat will begin automatically.",
		"type": "info", 
		"auto_advance": true,
		"delay": 4.0
	},
	
	"first_enemy": {
		"title": "Your First Battle",
		"description": "An enemy approaches! Combat will be handled automatically.",
		"instructions": "Watch the combat log to see what happens.",
		"type": "combat_trigger",
		"enemy_data": {
			"name": "Tutorial Rat",
			"hp": 8,
			"attack": 3,
			"defense": 0,
			"xp": 5,
			"status_effects": {}
		}
	},
	
	"combat_results": {
		"title": "Victory!",
		"description": "You defeated your first enemy and gained experience points.",
		"instructions": "Experience (XP) helps you level up and become stronger.",
		"type": "info",
		"auto_advance": true,
		"delay": 3.0
	},
	
	"inventory_intro": {
		"title": "Inventory System",
		"description": "Press I to open your inventory and manage your items.",
		"instructions": "Try opening your inventory now.",
		"type": "input_required",
		"required_input": "inventory",
		"hint": "Press the I key to open your inventory."
	},
	
	"equipment": {
		"title": "Equipment",
		"description": "You can equip weapons, armor, and trinkets to become more powerful.",
		"instructions": "Items in your inventory can be equipped by clicking on them.",
		"type": "info",
		"auto_advance": true,
		"delay": 4.0
	},
	
	"treasure_room": {
		"title": "Treasure Rooms",
		"description": "Some rooms contain valuable loot and items.",
		"instructions": "Move into the glowing room ahead to find treasure.",
		"type": "room_trigger",
		"room_type": "treasure"
	},
	
	"item_pickup": {
		"title": "Found an Item!",
		"description": "Items are automatically added to your inventory when found.",
		"instructions": "Check your inventory to see your new item.",
		"type": "info",
		"auto_advance": true,
		"delay": 3.0
	},
	
	"status_effects": {
		"title": "Status Effects",
		"description": "Some attacks can poison, freeze, or burn you. These effects last several turns.",
		"instructions": "Status effects appear in the combat log and affect your combat performance.",
		"type": "info",
		"auto_advance": true,
		"delay": 5.0
	},
	
	"merchant_intro": {
		"title": "Merchant Encounter",
		"description": "Merchants sell useful items and buy your unwanted gear.",
		"instructions": "Approach the merchant to see their wares.",
		"type": "room_trigger", 
		"room_type": "merchant"
	},
	
	"shopping": {
		"title": "Trading",
		"description": "You can buy items with gold or sell items you don't need.",
		"instructions": "Gold is earned by defeating enemies and selling items.",
		"type": "info",
		"auto_advance": true,
		"delay": 4.0
	},
	
	"rest_area": {
		"title": "Rest Areas",
		"description": "Rest areas are safe zones where you can recover health.",
		"instructions": "Move to the rest area to heal some of your wounds.",
		"type": "room_trigger",
		"room_type": "rest"
	},
	
	"healing": {
		"title": "Recovery",
		"description": "You recovered some health! Rest areas are safe from enemies.",
		"instructions": "Use rest areas strategically to stay healthy.",
		"type": "info",
		"auto_advance": true,
		"delay": 3.0
	},
	
	"traps_warning": {
		"title": "Beware of Traps",
		"description": "Some floor tiles hide dangerous traps that can hurt you.",
		"instructions": "Traps are random, so be prepared for surprises!",
		"type": "info",
		"auto_advance": true,
		"delay": 4.0
	},
	
	"boss_warning": {
		"title": "Boss Encounters",
		"description": "Each floor may have a powerful boss enemy with special abilities.",
		"instructions": "Bosses are much stronger than normal enemies and require strategy to defeat.",
		"type": "info",
		"auto_advance": true,
		"delay": 4.0
	},
	
	"progression": {
		"title": "Character Progression",
		"description": "As you level up, your HP, Attack, and Defense will increase.",
		"instructions": "Higher level characters can tackle more dangerous floors.",
		"type": "info",
		"auto_advance": true,
		"delay": 4.0
	},
	
	"floor_exit": {
		"title": "Floor Exit",
		"description": "Each floor has an exit that leads to the next level.",
		"instructions": "Find the exit to progress deeper into the dungeon.",
		"type": "room_trigger",
		"room_type": "exit"
	},
	
	"tutorial_complete": {
		"title": "Tutorial Complete!",
		"description": "You've learned the basics of Dungeon Crawler Carl!",
		"instructions": "Good luck on your adventure. Remember: explore carefully, fight wisely, and use your resources strategically.",
		"type": "completion",
		"rewards": {
			"gold": 100,
			"items": [
				{"type": "Item", "name": "Health Potion"},
				{"type": "Weapon", "name": "Tutorial Sword", "min_damage": 3, "max_damage": 6}
			]
		}
	}
}

func _ready() -> void:
	load_tutorial_progress()

func start_tutorial() -> void:
	if is_tutorial_active:
		return
	
	print("Starting tutorial...")
	is_tutorial_active = true
	current_step = ""
	
	# Start with the first step
	advance_to_step("welcome")

func advance_to_step(step_id: String) -> void:
	if not tutorial_steps.has(step_id):
		print("Warning: Unknown tutorial step: " + step_id)
		return
	
	current_step = step_id
	var step := tutorial_steps[step_id]
	
	print("\n=== Tutorial: " + step.get("title", "Unknown") + " ===")
	print(step.get("description", ""))
	print(step.get("instructions", ""))
	
	# Handle different step types
	match step.get("type", "info"):
		"info":
			if step.get("auto_advance", false):
				var delay := step.get("delay", 2.0)
				await get_tree().create_timer(delay).timeout
				_complete_current_step()
		
		"input_required":
			_show_input_hint(step.get("hint", "Follow the instructions."))
		
		"combat_trigger":
			_trigger_tutorial_combat(step.get("enemy_data", {}))
		
		"room_trigger":
			_setup_room_trigger(step.get("room_type", ""))
		
		"completion":
			_complete_tutorial(step.get("rewards", {}))

func _complete_current_step() -> void:
	if current_step == "":
		return
	
	completed_steps.append(current_step)
	tutorial_step_completed.emit(current_step)
	save_tutorial_progress()
	
	# Advance to next step
	var next_step := _get_next_step(current_step)
	if next_step != "":
		advance_to_step(next_step)
	else:
		complete_tutorial()

func _get_next_step(current: String) -> String:
	var step_order := [
		"welcome", "movement", "rooms", "combat_intro", "first_enemy", 
		"combat_results", "inventory_intro", "equipment", "treasure_room",
		"item_pickup", "status_effects", "merchant_intro", "shopping",
		"rest_area", "healing", "traps_warning", "boss_warning", 
		"progression", "floor_exit", "tutorial_complete"
	]
	
	var current_index := step_order.find(current)
	if current_index >= 0 and current_index < step_order.size() - 1:
		return step_order[current_index + 1]
	
	return ""

func on_player_input(input_type: String) -> void:
	if not is_tutorial_active:
		return
	
	var step := tutorial_steps.get(current_step, {})
	if step.get("type", "") == "input_required" and step.get("required_input", "") == input_type:
		_complete_current_step()

func on_room_entered(room_type: String) -> void:
	if not is_tutorial_active:
		return
	
	var step := tutorial_steps.get(current_step, {})
	if step.get("type", "") == "room_trigger" and step.get("room_type", "") == room_type:
		_complete_current_step()

func on_combat_completed(victory: bool) -> void:
	if not is_tutorial_active:
		return
	
	var step := tutorial_steps.get(current_step, {})
	if step.get("type", "") == "combat_trigger" and victory:
		_complete_current_step()

func _trigger_tutorial_combat(enemy_data: Dictionary) -> void:
	print("Tutorial combat triggered!")
	# This would integrate with the main combat system
	# For now, simulate a victory after a delay
	await get_tree().create_timer(2.0).timeout
	on_combat_completed(true)

func _setup_room_trigger(room_type: String) -> void:
	print("Look for a " + room_type + " room to continue.")

func _show_input_hint(hint: String) -> void:
	print("HINT: " + hint)
	hint_shown.emit(hint)

func _complete_tutorial(rewards: Dictionary) -> void:
	print("\n🎉 Tutorial completed!")
	
	# Apply rewards
	if rewards.has("gold"):
		print("Reward: " + str(rewards["gold"]) + " gold")
	
	if rewards.has("items"):
		var items := rewards["items"]
		print("Reward items:")
		for item in items:
			print("  - " + item.get("name", "Unknown Item"))
	
	is_tutorial_active = false
	tutorial_completed.emit()
	save_tutorial_progress()

func complete_tutorial() -> void:
	_complete_tutorial({"gold": 100})

func skip_tutorial() -> void:
	print("Skipping tutorial...")
	is_tutorial_active = false
	
	# Mark all steps as completed
	for step_id in tutorial_steps:
		if step_id not in completed_steps:
			completed_steps.append(step_id)
	
	save_tutorial_progress()
	tutorial_completed.emit()

func is_tutorial_completed() -> bool:
	return completed_steps.has("tutorial_complete")

func should_show_hint(context: String) -> bool:
	if not hint_system_enabled:
		return false
	
	# Show contextual hints for new players
	match context:
		"first_combat":
			return not completed_steps.has("first_enemy")
		"first_inventory":
			return not completed_steps.has("inventory_intro")
		"first_merchant":
			return not completed_steps.has("merchant_intro")
		"first_rest":
			return not completed_steps.has("rest_area")
		_:
			return false

func show_contextual_hint(context: String) -> void:
	if not should_show_hint(context):
		return
	
	var hints := {
		"low_health": "Your health is low! Look for a rest area or use a health potion.",
		"inventory_full": "Your inventory is full! Consider selling items to a merchant or using consumables.",
		"new_floor": "Welcome to a new floor! Be prepared for stronger enemies.",
		"boss_nearby": "You sense a powerful presence... A boss enemy may be nearby!",
		"level_up_available": "You have enough XP to level up! Your stats will increase automatically.",
		"merchant_available": "There's a merchant nearby. They buy and sell items.",
		"treasure_found": "You found a treasure room! These contain valuable items.",
		"trap_triggered": "You triggered a trap! Be more careful exploring.",
		"status_effect": "You have a status effect! Check the combat log for details.",
		"equipment_upgrade": "You found better equipment! Check your inventory to equip it."
	}
	
	var hint_text := hints.get(context, "")
	if hint_text != "":
		print("💡 HINT: " + hint_text)
		hint_shown.emit(hint_text)

func save_tutorial_progress() -> void:
	var save_data := {
		"completed_steps": completed_steps,
		"tutorial_active": is_tutorial_active,
		"current_step": current_step,
		"hint_system_enabled": hint_system_enabled,
		"version": "1.0"
	}
	
	var file := FileAccess.open(TUTORIAL_SAVE_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()

func load_tutorial_progress() -> void:
	if not FileAccess.file_exists(TUTORIAL_SAVE_FILE):
		return
	
	var file := FileAccess.open(TUTORIAL_SAVE_FILE, FileAccess.READ)
	if file:
		var json_string := file.get_as_text()
		file.close()
		
		var json := JSON.new()
		if json.parse(json_string) == OK:
			var data := json.data
			if typeof(data) == TYPE_DICTIONARY:
				completed_steps = data.get("completed_steps", [])
				is_tutorial_active = data.get("tutorial_active", false)
				current_step = data.get("current_step", "")
				hint_system_enabled = data.get("hint_system_enabled", true)

func reset_tutorial() -> void:
	completed_steps.clear()
	is_tutorial_active = false
	current_step = ""
	hint_system_enabled = true
	save_tutorial_progress()
	print("Tutorial progress reset!")

func enable_hint_system(enabled: bool) -> void:
	hint_system_enabled = enabled
	save_tutorial_progress()

func get_tutorial_progress() -> Dictionary:
	var total_steps := tutorial_steps.size()
	var completed_count := completed_steps.size()
	
	return {
		"completed_steps": completed_count,
		"total_steps": total_steps,
		"percentage": float(completed_count) / float(total_steps) * 100.0,
		"is_complete": is_tutorial_completed(),
		"current_step": current_step
	}

func get_tutorial_status() -> String:
	if is_tutorial_completed():
		return "Tutorial completed"
	elif is_tutorial_active:
		return "Tutorial in progress: " + current_step
	elif completed_steps.size() > 0:
		var progress := get_tutorial_progress()
		return "Tutorial partially completed (%.0f%%)" % progress.percentage
	else:
		return "Tutorial not started"

# Debug and testing functions
func force_complete_step(step_id: String) -> void:
	if step_id in tutorial_steps and step_id not in completed_steps:
		completed_steps.append(step_id)
		save_tutorial_progress()
		print("Force completed tutorial step: " + step_id)

func simulate_tutorial_run() -> void:
	print("Simulating full tutorial run...")
	start_tutorial()
	
	# Simulate all steps
	for step_id in tutorial_steps:
		await get_tree().create_timer(0.5).timeout
		force_complete_step(step_id)
	
	print("Tutorial simulation complete!")

func get_available_hints() -> Array:
	return [
		"low_health", "inventory_full", "new_floor", "boss_nearby",
		"level_up_available", "merchant_available", "treasure_found",
		"trap_triggered", "status_effect", "equipment_upgrade"
	]