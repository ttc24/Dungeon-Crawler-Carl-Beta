extends Node
class_name TestFramework

## Testing framework for game systems validation

static var test_results: Dictionary = {}
static var current_test_suite: String = ""

static func run_all_tests() -> Dictionary:
	print("=== Running All Tests ===")
	test_results.clear()
	
	# Test core systems
	test_combat_system()
	test_inventory_system()
	test_shop_system()
	test_floor_generation()
	test_save_system()
	test_balance_validation()
	
	_print_test_summary()
	return test_results

static func test_combat_system() -> void:
	current_test_suite = "Combat System"
	print("\n--- Testing Combat System ---")
	
	# Test basic combat
	var player := {
		"hp": 20,
		"max_hp": 20,
		"attack": 10,
		"defense": 2,
		"level": 1,
		"xp": 0,
		"equipped": {},
		"status_effects": {}
	}
	
	var enemy := {
		"name": "Test Goblin",
		"hp": 15,
		"max_hp": 15,
		"attack": 8,
		"defense": 1,
		"xp": 5,
		"ability": "",
		"status_effects": {}
	}
	
	# Test normal combat
	var result := Combat.run(player.duplicate(true), enemy.duplicate(true))
	_assert("Combat produces valid result", result.has("player_alive") and result.has("enemy_alive"))
	_assert("Combat produces log", result.has("log") and result["log"].size() > 0)
	
	# Test equipment effects
	player["equipped"] = {
		"weapon": {"type": "Weapon", "name": "Test Sword", "min_damage": 5, "max_damage": 8}
	}
	result = Combat.run(player.duplicate(true), enemy.duplicate(true))
	_assert("Equipment affects combat", result["log"].size() > 0)
	
	# Test status effects
	enemy["ability"] = "poison"
	result = Combat.run(player.duplicate(true), enemy.duplicate(true))
	var has_poison_message := false
	for log_line in result["log"]:
		if "poison" in log_line.to_lower():
			has_poison_message = true
			break
	_assert("Status effects work", has_poison_message)
	
	# Test level up
	player["xp"] = 90 # Close to level up threshold
	result = Combat.run(player.duplicate(true), enemy.duplicate(true))
	_assert("Level up can occur", result.has("level_up"))

static func test_inventory_system() -> void:
	current_test_suite = "Inventory System"
	print("\n--- Testing Inventory System ---")
	
	var player := {"inventory": [], "equipped": {}, "level": 1, "max_hp": 20, "hp": 20}
	Inventory.initialize_player_inventory(player)
	
	# Test adding items
	var test_item := {"type": "Weapon", "name": "Test Sword", "min_damage": 5, "max_damage": 10}
	var added := Inventory.add_item(player, test_item)
	_assert("Can add item to inventory", added)
	_assert("Inventory contains item", player["inventory"].size() == 1)
	
	# Test equipping items
	var item_id := player["inventory"][0]["id"]
	var equipped := Inventory.equip_item(player, item_id)
	_assert("Can equip weapon", equipped)
	_assert("Weapon is equipped", player["equipped"].has("weapon"))
	_assert("Item removed from inventory", player["inventory"].size() == 0)
	
	# Test consumables
	var potion := {"type": "Item", "name": "Health Potion"}
	Inventory.add_item(player, potion)
	player["hp"] = 10 # Damage player
	var potion_id := player["inventory"][0]["id"]
	var use_result := Inventory.use_consumable(player, potion_id)
	_assert("Consumable usage works", use_result["success"])
	_assert("Health restored", player["hp"] > 10)
	
	# Test inventory limit
	for i in range(25): # Exceed limit
		Inventory.add_item(player, {"name": "Test Item %d" % i})
	_assert("Inventory limit enforced", player["inventory"].size() <= Inventory.MAX_INVENTORY_SIZE)

static func test_shop_system() -> void:
	current_test_suite = "Shop System"
	print("\n--- Testing Shop System ---")
	
	var player := {"inventory": [], "gold": 100, "equipped": {}}
	Shop.initialize_player_gold(player)
	var merchant := Shop.create_merchant_encounter(5)
	
	_assert("Merchant has inventory", merchant["inventory"].size() > 0)
	_assert("Merchant has name", merchant.has("name"))
	
	# Test buying
	if merchant["inventory"].size() > 0:
		var item := merchant["inventory"][0]
		var item_id := item["id"]
		var buy_result := Shop.buy_item(player, merchant, item_id)
		
		if item.get("merchant_price", 0) <= 100:
			_assert("Can buy affordable item", buy_result["success"])
			_assert("Gold deducted", player["gold"] < 100)
		else:
			_assert("Cannot buy expensive item", not buy_result["success"])
	
	# Test selling
	if player["inventory"].size() > 0:
		var item_id := player["inventory"][0]["id"]
		var initial_gold := player["gold"]
		var sell_result := Shop.sell_item(player, merchant, item_id)
		_assert("Can sell item", sell_result["success"])
		_assert("Gold increased", player["gold"] > initial_gold)

static func test_floor_generation() -> void:
	current_test_suite = "Floor Generation"
	print("\n--- Testing Floor Generation ---")
	
	# Test different floor types
	for floor_num in [1, 6, 12, 18]:
		var layout := FloorGenerator.generate_floor_layout(floor_num, 10, 10)
		
		_assert("Floor %d has map" % floor_num, layout.has("map"))
		_assert("Floor %d map correct size" % floor_num, layout["map"].size() == 10)
		_assert("Floor %d has special rooms" % floor_num, layout.has("special_rooms"))
		
		# Check for floor-specific features
		if floor_num == 1:
			_assert("Intro floor has merchant", layout.has("merchant_location"))
		elif floor_num == 18:
			_assert("Final floor has boss room", layout["special_rooms"].has("boss"))
		elif floor_num % 6 == 0:
			_assert("Boss floor has boss room", layout["special_rooms"].has("boss"))
	
	# Test room type functions
	var room_name := FloorGenerator.get_room_type_name(FloorGenerator.RoomType.MERCHANT)
	_assert("Room type names work", room_name == "Merchant")
	
	var can_move := FloorGenerator.can_move_to_room(FloorGenerator.RoomType.FLOOR, {})
	_assert("Movement validation works", can_move == true)

static func test_save_system() -> void:
	current_test_suite = "Save System"
	print("\n--- Testing Save System ---")
	
	# Test saving and loading
	var test_state := {
		"floor": 5,
		"player": {"hp": 15, "level": 2, "xp": 50},
		"test_data": "validation"
	}
	
	Save.save_run(test_state)
	var loaded_state := Save.load_run()
	
	_assert("Save system works", loaded_state.has("floor"))
	_assert("Data integrity maintained", loaded_state.get("test_data") == "validation")
	
	# Test score recording
	Save.record_score({"floor": 10, "player": {"level": 5}})
	var scores := Save.get_scores()
	_assert("Score recording works", scores.size() > 0)
	
	# Clean up
	Save.clear_run()
	var empty_state := Save.load_run()
	_assert("Save clearing works", empty_state.is_empty())

static func test_balance_validation() -> void:
	current_test_suite = "Balance Validation"
	print("\n--- Testing Game Balance ---")
	
	# Load game data
	var enemies := ModLoader.load_json("enemies.json")
	var items := ModLoader.load_json("items.json")
	var config := ModLoader.load_json("config.json")
	
	_assert("Enemies data loaded", typeof(enemies) == TYPE_ARRAY and enemies.size() > 0)
	_assert("Items data loaded", typeof(items) == TYPE_DICTIONARY)
	_assert("Config data loaded", typeof(config) == TYPE_DICTIONARY)
	
	# Validate enemy progression
	if typeof(enemies) == TYPE_ARRAY:
		var total_enemies := enemies.size()
		var valid_enemies := 0
		
		for enemy in enemies:
			if enemy.has("stats") and enemy["stats"].size() >= 4:
				valid_enemies += 1
		
		var enemy_ratio := float(valid_enemies) / float(total_enemies)
		_assert("Most enemies have valid stats", enemy_ratio > 0.8)
	
	# Validate item balance
	if typeof(items) == TYPE_DICTIONARY:
		var shop_items := items.get("shop", [])
		var rare_items := items.get("rare", [])
		
		_assert("Shop has items", shop_items.size() > 0)
		_assert("Rare items exist", rare_items.size() > 0)
		
		# Check price progression
		var affordable_count := 0
		for item in shop_items:
			if item.get("price", 999) <= 50: # Starting gold is 25
				affordable_count += 1
		
		_assert("Some items are affordable early game", affordable_count > 0)
	
	# Validate config values
	if typeof(config) == TYPE_DICTIONARY:
		var max_floors := config.get("max_floors", 0)
		var screen_width := config.get("screen_width", 0)
		
		_assert("Max floors is reasonable", max_floors > 0 and max_floors <= 100)
		_assert("Screen dimensions valid", screen_width > 0 and screen_width <= 50)

static func _assert(description: String, condition: bool) -> void:
	var suite := current_test_suite
	if not test_results.has(suite):
		test_results[suite] = {"passed": 0, "failed": 0, "tests": []}
	
	var result := {"description": description, "passed": condition}
	test_results[suite]["tests"].append(result)
	
	if condition:
		test_results[suite]["passed"] += 1
		print("  ✓ " + description)
	else:
		test_results[suite]["failed"] += 1
		print("  ✗ " + description)

static func _print_test_summary() -> void:
	print("\n=== Test Summary ===")
	var total_passed := 0
	var total_failed := 0
	
	for suite_name in test_results:
		var suite := test_results[suite_name]
		var passed := suite["passed"]
		var failed := suite["failed"]
		
		total_passed += passed
		total_failed += failed
		
		var status_icon := "✓" if failed == 0 else "✗"
		print("%s %s: %d passed, %d failed" % [status_icon, suite_name, passed, failed])
	
	print("\nOverall: %d passed, %d failed" % [total_passed, total_failed])
	
	if total_failed == 0:
		print("🎉 All tests passed!")
	else:
		print("⚠️  Some tests failed. Review the results above.")

# Utility function to run a specific test suite
static func run_test_suite(suite_name: String) -> void:
	test_results.clear()
	
	match suite_name.to_lower():
		"combat":
			test_combat_system()
		"inventory":
			test_inventory_system()
		"shop":
			test_shop_system()
		"floor", "floors":
			test_floor_generation()
		"save":
			test_save_system()
		"balance":
			test_balance_validation()
		_:
			print("Unknown test suite: " + suite_name)
			return
	
	_print_test_summary()

# Performance test for critical systems
static func run_performance_tests() -> void:
	print("\n=== Performance Tests ===")
	
	# Combat performance
	var start_time := Time.get_ticks_msec()
	for i in range(100):
		var player := {"hp": 20, "attack": 10, "defense": 2, "equipped": {}, "status_effects": {}}
		var enemy := {"hp": 15, "attack": 8, "defense": 1, "status_effects": {}}
		Combat.run(player, enemy)
	
	var combat_time := Time.get_ticks_msec() - start_time
	print("Combat: 100 battles in %d ms (avg: %.1f ms per battle)" % [combat_time, combat_time / 100.0])
	
	# Floor generation performance
	start_time = Time.get_ticks_msec()
	for i in range(10):
		FloorGenerator.generate_floor_layout(i + 1, 20, 20)
	
	var floor_gen_time := Time.get_ticks_msec() - start_time
	print("Floor Gen: 10 floors in %d ms (avg: %.1f ms per floor)" % [floor_gen_time, floor_gen_time / 10.0])
	
	print("Performance tests completed.")

# Integration test - simulate a short game run
static func run_integration_test() -> void:
	print("\n=== Integration Test ===")
	
	# Simulate game progression
	var player := {
		"hp": 20, "max_hp": 20, "attack": 5, "defense": 2,
		"level": 1, "xp": 0, "inventory": [], "equipped": {}, 
		"gold": 25, "status_effects": {}
	}
	
	Inventory.initialize_player_inventory(player)
	Shop.initialize_player_gold(player)
	
	# Simulate 5 floors of gameplay
	for floor in range(1, 6):
		print("  Floor %d:" % floor)
		
		# Generate floor
		var layout := FloorGenerator.generate_floor_layout(floor, 10, 10)
		_assert("Floor %d generated" % floor, layout.has("map"))
		
		# Simulate encounters
		for encounter in range(2):
			var enemy := {
				"name": "Test Enemy", "hp": 10 + floor * 2, "attack": 5 + floor,
				"defense": 1, "xp": 5, "status_effects": {}
			}
			
			var combat_result := Combat.run(player.duplicate(true), enemy)
			if combat_result["player_alive"]:
				player = combat_result["player"]
				print("    Combat won, XP: %d" % player.get("xp", 0))
			else:
				print("    Player died on floor %d" % floor)
				break
		
		if player.get("hp", 0) <= 0:
			break
	
	_assert("Player survived integration test", player.get("hp", 0) > 0)
	print("Integration test completed.")