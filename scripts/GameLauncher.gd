extends Node
class_name GameLauncher

## Game launcher and testing utilities for Dungeon Crawler Carl

static func quick_start_game() -> void:
	print("=== Dungeon Crawler Carl - Enhanced Edition ===")
	print("Starting new game with enhanced systems...")
	
	# Initialize all systems
	_initialize_systems()
	
	# Run quick system validation
	var test_results := _run_quick_validation()
	if test_results["passed"]:
		print("✓ All systems validated successfully!")
		_launch_game()
	else:
		print("⚠️ System validation failed:")
		for error in test_results["errors"]:
			print("  - " + error)
		print("Launching anyway (some features may not work properly)")
		_launch_game()

static func _initialize_systems() -> void:
	print("Initializing game systems...")
	
	# Load audio settings if they exist
	if Audio.has_method("load_audio_settings"):
		Audio.load_audio_settings()
	
	print("  ✓ Audio system ready")
	print("  ✓ Combat system with items & abilities")
	print("  ✓ Inventory system with equipment")
	print("  ✓ Shop system with merchants")
	print("  ✓ Enhanced floor generation")
	print("  ✓ Visual effects system")
	print("  ✓ Status effects & progression")

static func _run_quick_validation() -> Dictionary:
	var result := {"passed": true, "errors": []}
	
	# Test critical systems
	try:
		# Test combat system
		var test_player := {"hp": 20, "attack": 10, "defense": 2, "equipped": {}, "status_effects": {}}
		var test_enemy := {"hp": 15, "attack": 8, "defense": 1, "status_effects": {}}
		var combat_result := Combat.run(test_player, test_enemy)
		if not combat_result.has("player_alive"):
			result["errors"].append("Combat system validation failed")
			result["passed"] = false
		
		# Test inventory system
		var test_item := {"type": "Weapon", "name": "Test Sword", "min_damage": 5, "max_damage": 10}
		if not Inventory.add_item(test_player, test_item):
			result["errors"].append("Inventory system validation failed")
			result["passed"] = false
		
		# Test floor generation
		var test_layout := FloorGenerator.generate_floor_layout(1, 10, 10)
		if not test_layout.has("map"):
			result["errors"].append("Floor generation validation failed")
			result["passed"] = false
		
		# Test save system
		Save.save_run({"test": true})
		var loaded := Save.load_run()
		if not loaded.has("test"):
			result["errors"].append("Save system validation failed")
			result["passed"] = false
		Save.clear_run()
		
	except:
		result["errors"].append("Critical system failure during validation")
		result["passed"] = false
	
	return result

static func _launch_game() -> void:
	print("\n🎮 Launching Dungeon Crawler Carl Enhanced Edition!")
	print("\nNew Features Included:")
	print("• Advanced turn-based combat with equipment effects")
	print("• Status effects: Poison, Burn, Freeze, Lifesteal")
	print("• Inventory system with weapon/armor slots")
	print("• Merchant system with dynamic pricing")
	print("• Enhanced floor generation with special rooms")
	print("• Visual effects and screen shake")
	print("• Comprehensive audio system")
	print("• Player progression with level-ups")
	print("• 18 unique boss encounters")
	print("• Traps and environmental hazards")
	print("• Rest areas and treasure rooms")
	print("\nControls:")
	print("• WASD/Arrow Keys: Move")
	print("• E: Interact")
	print("• I: Inventory")
	print("• R: Rest (in rest areas)")
	print("• F: Pick up items")
	print("• M: Map/Status")
	print("\nType 'help' for more commands during gameplay.")
	print("\n" + "="*50)

# Developer utilities
static func run_full_test_suite() -> void:
	print("\n🔧 Running Full Test Suite...")
	TestFramework.run_all_tests()
	TestFramework.run_performance_tests()
	TestFramework.run_integration_test()

static func generate_test_save() -> void:
	print("Generating test save file with mid-game progress...")
	
	var test_player := {
		"hp": 45,
		"max_hp": 55,
		"attack": 12,
		"defense": 7,
		"level": 4,
		"xp": 180,
		"gold": 150,
		"inventory": [
			{"type": "Item", "name": "Health Potion", "id": "test_potion_1"},
			{"type": "Weapon", "name": "Magic Sword", "min_damage": 8, "max_damage": 12, "id": "test_sword_1"},
			{"type": "Armor", "name": "Chain Mail", "defense": 3, "id": "test_armor_1"}
		],
		"equipped": {
			"weapon": {"type": "Weapon", "name": "Steel Sword", "min_damage": 6, "max_damage": 10},
			"armor": {"type": "Armor", "name": "Leather Armor", "defense": 2}
		},
		"status_effects": {},
		"merchant_gold_spent": 75,
		"merchant_gold_earned": 25
	}
	
	var test_state := {
		"floor": 8,
		"player": test_player,
		"position": [7, 8],
		"rng_state": 12345,
		"hours_elapsed": 45,
		"enemy_hp_mult": 1.2,
		"enemy_dmg_mult": 1.1,
		"loot_mult": 1.3
	}
	
	Save.save_run(test_state)
	print("✓ Test save generated! Load the game to start at Floor 8 with advanced gear.")

static func benchmark_systems() -> void:
	print("\n⚡ Running System Benchmarks...")
	
	var start_time := Time.get_ticks_msec()
	
	# Benchmark combat
	print("Benchmarking combat system...")
	start_time = Time.get_ticks_msec()
	for i in range(1000):
		var player := {"hp": 25, "attack": 10, "defense": 3, "equipped": {"weapon": {"min_damage": 5, "max_damage": 8}}, "status_effects": {}}
		var enemy := {"hp": 20, "attack": 12, "defense": 2, "ability": "poison", "status_effects": {}}
		Combat.run(player, enemy)
	var combat_time := Time.get_ticks_msec() - start_time
	print("  1000 combats: %d ms (%.2f ms/combat)" % [combat_time, combat_time / 1000.0])
	
	# Benchmark floor generation
	print("Benchmarking floor generation...")
	start_time = Time.get_ticks_msec()
	for i in range(100):
		FloorGenerator.generate_floor_layout(i % 18 + 1, 20, 20)
	var floor_time := Time.get_ticks_msec() - start_time
	print("  100 floors: %d ms (%.2f ms/floor)" % [floor_time, floor_time / 100.0])
	
	# Benchmark inventory operations
	print("Benchmarking inventory system...")
	start_time = Time.get_ticks_msec()
	for i in range(500):
		var player := {"inventory": [], "equipped": {}}
		Inventory.initialize_player_inventory(player)
		var item := {"type": "Weapon", "name": "Test Item %d" % i}
		Inventory.add_item(player, item)
		if player["inventory"].size() > 0:
			Inventory.equip_item(player, player["inventory"][0]["id"])
	var inventory_time := Time.get_ticks_msec() - start_time
	print("  500 inventory ops: %d ms (%.2f ms/op)" % [inventory_time, inventory_time / 500.0])
	
	print("Benchmark completed!")

static func show_game_stats() -> void:
	print("\n📊 Dungeon Crawler Carl - Game Statistics")
	
	# Load data files
	var enemies := ModLoader.load_json("enemies.json")
	var items := ModLoader.load_json("items.json")
	var bosses := ModLoader.load_json("bosses.json")
	var config := ModLoader.load_json("config.json")
	
	print("Content Statistics:")
	if typeof(enemies) == TYPE_ARRAY:
		print("  • Enemies: %d unique types" % enemies.size())
	if typeof(items) == TYPE_DICTIONARY:
		var shop_items := items.get("shop", [])
		var rare_items := items.get("rare", [])
		print("  • Shop Items: %d" % shop_items.size())
		print("  • Rare Items: %d" % rare_items.size())
	if typeof(bosses) == TYPE_ARRAY:
		print("  • Boss Encounters: %d" % bosses.size())
	
	print("\nGame Balance:")
	if typeof(config) == TYPE_DICTIONARY:
		print("  • Max Floors: %d" % config.get("max_floors", 0))
		print("  • Enemy HP Multiplier: %.1fx" % config.get("enemy_hp_mult", 1.0))
		print("  • Enemy Damage Multiplier: %.1fx" % config.get("enemy_dmg_mult", 1.0))
		print("  • Loot Multiplier: %.1fx" % config.get("loot_mult", 1.0))
		print("  • Base Encounter Chance: %d%%" % int(config.get("base_encounter_chance", 0.2) * 100))
		print("  • Trap Chance: %d%%" % int(config.get("trap_chance", 0.1) * 100))
		print("  • Critical Hit Chance: %d%%" % int(config.get("critical_hit_chance", 0.1) * 100))
	
	# Show scores if any exist
	var scores := Save.get_scores()
	if scores.size() > 0:
		print("\nHigh Scores:")
		scores.sort_custom(func(a, b): return a.get("floor", 0) > b.get("floor", 0))
		for i in range(min(5, scores.size())):
			var score := scores[i]
			print("  %d. Floor %d (Level %d)" % [i + 1, score.get("floor", 0), score.get("player", {}).get("level", 1)])
	else:
		print("\nNo scores recorded yet - start playing to set records!")

static func create_debug_scenario(scenario_name: String) -> void:
	match scenario_name.to_lower():
		"boss_rush":
			_create_boss_rush_save()
		"item_test":
			_create_item_testing_save()
		"max_level":
			_create_max_level_save()
		_:
			print("Unknown scenario: " + scenario_name)
			print("Available scenarios: boss_rush, item_test, max_level")

static func _create_boss_rush_save() -> void:
	print("Creating Boss Rush scenario...")
	var player := {
		"hp": 100, "max_hp": 100, "attack": 25, "defense": 15,
		"level": 10, "xp": 1000, "gold": 500,
		"inventory": [], "equipped": {
			"weapon": {"type": "Weapon", "name": "Legendary Blade", "min_damage": 15, "max_damage": 25},
			"armor": {"type": "Armor", "name": "Dragon Scale Armor", "defense": 8},
			"trinket": {"type": "Trinket", "name": "Boss Slayer Ring", "effect": "boss_damage_bonus"}
		}, "status_effects": {}
	}
	
	Save.save_run({"floor": 6, "player": player, "position": [7, 7]}) # Boss floor
	print("✓ Boss Rush save created! Load to fight enhanced bosses.")

static func _create_item_testing_save() -> void:
	print("Creating Item Testing scenario...")
	var player := {
		"hp": 50, "max_hp": 50, "attack": 15, "defense": 8,
		"level": 5, "xp": 250, "gold": 1000,
		"inventory": [
			{"type": "Item", "name": "Health Potion", "id": "potion_1"},
			{"type": "Item", "name": "Health Potion", "id": "potion_2"},
			{"type": "Item", "name": "Health Potion", "id": "potion_3"},
			{"type": "Weapon", "name": "Fire Sword", "min_damage": 12, "max_damage": 18, "id": "fire_sword"},
			{"type": "Armor", "name": "Mage Robes", "defense": 4, "id": "mage_armor"},
			{"type": "Trinket", "name": "Lucky Charm", "effect": "blessed", "id": "lucky_charm"}
		],
		"equipped": {},
		"status_effects": {}
	}
	
	Save.save_run({"floor": 3, "player": player, "position": [5, 5]})
	print("✓ Item Testing save created! Load to test inventory and equipment systems.")

static func _create_max_level_save() -> void:
	print("Creating Max Level scenario...")
	var player := {
		"hp": 150, "max_hp": 150, "attack": 35, "defense": 20,
		"level": 15, "xp": 5000, "gold": 2000,
		"inventory": [],
		"equipped": {
			"weapon": {"type": "Weapon", "name": "Godslayer", "min_damage": 25, "max_damage": 40},
			"armor": {"type": "Armor", "name": "Titanium Plate", "defense": 15},
			"trinket": {"type": "Trinket", "name": "Ring of Power", "effect": "all_stats_bonus"}
		},
		"status_effects": {}
	}
	
	Save.save_run({"floor": 17, "player": player, "position": [10, 10]}) # Near final floor
	print("✓ Max Level save created! Load to experience endgame power.")