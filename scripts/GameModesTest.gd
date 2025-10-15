extends Node
class_name GameModesTest

## Comprehensive test script for New Game Plus and replayability features

var game_modes: GameModes

func _ready() -> void:
	game_modes = GameModes.new()
	add_child(game_modes)
	print("=== Game Modes & New Game Plus Test Suite ===\n")
	run_all_tests()

func run_all_tests() -> void:
	test_initial_state()
	test_difficulty_modes()
	test_special_modes()
	test_new_game_plus_unlock()
	test_new_game_plus_creation()
	test_unlock_requirements()
	test_daily_challenge()
	test_mode_persistence()
	print("\n=== All tests completed! ===")

func test_initial_state() -> void:
	print("Testing initial state...")
	
	# Check default states
	assert(game_modes.current_game_mode == "normal", "Default game mode should be normal")
	assert(game_modes.current_difficulty == "normal", "Default difficulty should be normal")
	assert(game_modes.new_game_plus_unlocked == false, "NG+ should start locked")
	assert(game_modes.ng_plus_completions == 0, "NG+ completions should start at 0")
	
	# Check available modes
	var difficulties = game_modes.get_available_difficulties()
	print("  Available difficulties: %d" % difficulties.size())
	assert(difficulties.size() >= 3, "Should have at least 3 difficulty modes")
	
	var special_modes = game_modes.get_available_special_modes()
	print("  Available special modes: %d" % special_modes.size())
	assert(special_modes.size() >= 2, "Should have at least 2 special modes")
	
	game_modes.print_mode_status()
	print("  ✓ Initial state test passed\n")

func test_difficulty_modes() -> void:
	print("Testing difficulty modes...")
	
	# Test setting different difficulties
	assert(game_modes.set_difficulty_mode("tourist"), "Should be able to set tourist mode")
	assert(game_modes.current_difficulty == "tourist", "Current difficulty should be tourist")
	
	assert(game_modes.set_difficulty_mode("hard"), "Should be able to set hard mode")
	assert(game_modes.current_difficulty == "hard", "Current difficulty should be hard")
	
	# Test setting invalid difficulty
	assert(not game_modes.set_difficulty_mode("invalid"), "Should not be able to set invalid difficulty")
	
	# Test locked difficulty (nightmare should be locked initially)
	assert(not game_modes.set_difficulty_mode("nightmare"), "Nightmare should be locked initially")
	
	print("  ✓ Difficulty modes test passed\n")

func test_special_modes() -> void:
	print("Testing special modes...")
	
	# Test setting available special modes
	assert(game_modes.set_special_mode("speed_run"), "Should be able to set speed run mode")
	assert(game_modes.current_game_mode == "speed_run", "Current mode should be speed_run")
	
	assert(game_modes.set_special_mode("daily_challenge"), "Should be able to set daily challenge")
	assert(game_modes.current_game_mode == "daily_challenge", "Current mode should be daily_challenge")
	
	# Reset to normal
	game_modes.current_game_mode = "normal"
	
	# Test locked special mode (endless should be locked initially)
	assert(not game_modes.set_special_mode("endless_mode"), "Endless mode should be locked initially")
	
	print("  ✓ Special modes test passed\n")

func test_new_game_plus_unlock() -> void:
	print("Testing New Game Plus unlock...")
	
	# Initially should not be unlocked
	assert(not game_modes.new_game_plus_unlocked, "NG+ should start locked")
	
	# Test unlock
	game_modes.unlock_new_game_plus()
	assert(game_modes.new_game_plus_unlocked, "NG+ should be unlocked after unlock call")
	
	# Test that unlocking again doesn't change anything
	game_modes.unlock_new_game_plus()
	assert(game_modes.new_game_plus_unlocked, "NG+ should remain unlocked")
	
	print("  ✓ New Game Plus unlock test passed\n")

func test_new_game_plus_creation() -> void:
	print("Testing New Game Plus character creation...")
	
	# Ensure NG+ is unlocked
	if not game_modes.new_game_plus_unlocked:
		game_modes.unlock_new_game_plus()
	
	# Create some fake save data
	var fake_save = {
		"player": {
			"hp": 50,
			"max_hp": 50,
			"attack": 15,
			"defense": 8,
			"level": 10,
			"gold": 500,
			"xp": 1000
		},
		"floor": 18
	}
	Save.save_run(fake_save)
	
	# Start New Game Plus
	assert(game_modes.start_new_game_plus(), "Should be able to start NG+")
	assert(game_modes.ng_plus_completions == 1, "NG+ completion count should increase")
	
	# Check that save was created with NG+ data
	var ng_save = Save.load_run()
	assert(typeof(ng_save) == TYPE_DICTIONARY, "NG+ save should be a dictionary")
	assert(ng_save.has("ng_plus"), "NG+ save should have ng_plus field")
	assert(ng_save["ng_plus"] == 1, "NG+ save should have correct completion count")
	
	var ng_player = ng_save.get("player", {})
	print("  NG+ Character stats:")
	print("    Level: %d" % ng_player.get("level", 0))
	print("    HP: %d" % ng_player.get("hp", 0))
	print("    Attack: %d" % ng_player.get("attack", 0))
	print("    Defense: %d" % ng_player.get("defense", 0))
	print("    Gold: %d" % ng_player.get("gold", 0))
	
	# Verify NG+ bonuses were applied
	assert(ng_player.get("level", 0) > 1, "NG+ character should have higher level")
	assert(ng_player.get("gold", 0) >= 150, "NG+ character should have carried over gold")
	
	print("  ✓ New Game Plus creation test passed\n")

func test_unlock_requirements() -> void:
	print("Testing unlock requirements...")
	
	# Test difficulty unlock
	game_modes.check_unlock_requirements("the_crawler", "hard_mode_complete")
	assert(game_modes.difficulty_modes["nightmare"]["unlocked"], "Nightmare should unlock after hard completion")
	
	# Test special mode unlock
	game_modes.check_unlock_requirements("", "normal_mode_complete")
	assert(game_modes.special_game_modes["endless_mode"]["unlocked"], "Endless mode should unlock after normal completion")
	
	print("  ✓ Unlock requirements test passed\n")

func test_daily_challenge() -> void:
	print("Testing daily challenge generation...")
	
	var challenge = game_modes.generate_daily_challenge()
	assert(typeof(challenge) == TYPE_DICTIONARY, "Challenge should be a dictionary")
	assert(challenge.has("seed"), "Challenge should have a seed")
	assert(challenge.has("date"), "Challenge should have a date")
	assert(challenge.has("modifiers"), "Challenge should have modifiers")
	assert(challenge.has("rules"), "Challenge should have rules")
	assert(challenge.has("description"), "Challenge should have a description")
	
	print("  Today's challenge:")
	print("    Date: %s" % challenge["date"])
	print("    Seed: %d" % challenge["seed"])
	print("    Description: %s" % challenge["description"])
	print("    Rules: %s" % str(challenge["rules"]))
	
	# Test that same date gives same challenge
	var challenge2 = game_modes.generate_daily_challenge()
	assert(challenge["seed"] == challenge2["seed"], "Same day should give same challenge")
	
	print("  ✓ Daily challenge test passed\n")

func test_mode_persistence() -> void:
	print("Testing mode persistence...")
	
	# Set specific modes
	game_modes.set_difficulty_mode("hard")
	game_modes.set_special_mode("speed_run")
	
	# Save and reload
	game_modes.save_game_mode_progress()
	
	# Create new instance and load
	var new_game_modes = GameModes.new()
	add_child(new_game_modes)
	
	# Check that settings were preserved
	assert(new_game_modes.current_difficulty == "hard", "Difficulty should be preserved")
	assert(new_game_modes.current_game_mode == "speed_run", "Game mode should be preserved")
	assert(new_game_modes.new_game_plus_unlocked == game_modes.new_game_plus_unlocked, "NG+ status should be preserved")
	
	new_game_modes.queue_free()
	print("  ✓ Mode persistence test passed\n")

func demonstrate_full_feature_set() -> void:
	print("=== DEMONSTRATING FULL FEATURE SET ===\n")
	
	print("1. DIFFICULTY MODES:")
	var difficulties = game_modes.get_available_difficulties()
	for diff in difficulties:
		print("   • %s: %s" % [diff["name"], diff["description"]])
		var modifiers = diff["modifiers"]
		if modifiers.get("enemy_hp_mult", 1.0) != 1.0:
			print("     - Enemy HP: x%.1f" % modifiers["enemy_hp_mult"])
		if modifiers.get("loot_mult", 1.0) != 1.0:
			print("     - Loot rate: x%.1f" % modifiers["loot_mult"])
	
	print("\n2. SPECIAL MODES:")
	var special_modes = game_modes.get_available_special_modes()
	for mode in special_modes:
		print("   • %s: %s" % [mode["name"], mode["description"]])
		if mode.has("features"):
			print("     - Features: %s" % ", ".join(mode["features"]))
	
	print("\n3. NEW GAME PLUS FEATURES:")
	var ng_features = game_modes.new_game_plus_features
	print("   • Carry over %d%% of gold" % (ng_features["carry_over"]["gold"] * 100))
	print("   • +%d stat points per completion" % ng_features["bonuses"]["bonus_stats"])
	print("   • +%d%% rare item chance per completion" % (ng_features["bonuses"]["rare_item_chance"] * 100))
	print("   • Access to secret floors and content")
	
	print("\n4. CURRENT STATUS:")
	var mode_info = game_modes.get_current_mode_info()
	print("   • Current Mode: %s" % mode_info["game_mode"])
	print("   • Current Difficulty: %s" % mode_info["difficulty"])
	print("   • New Game Plus: %s" % ("Available" if mode_info["ng_plus"] else "Locked"))
	if mode_info["ng_plus"]:
		print("   • NG+ Completions: %d" % mode_info["ng_plus_count"])
	
	print("\n5. DAILY CHALLENGE SAMPLE:")
	var challenge = game_modes.generate_daily_challenge()
	print("   • %s" % challenge["description"])
	print("   • Rules: %s" % ", ".join(challenge["rules"]))
	
	print("\n=== FEATURE DEMONSTRATION COMPLETE ===")

# Example usage and testing
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				print("\n--- Running full test suite ---")
				run_all_tests()
			KEY_2:
				print("\n--- Demonstrating features ---")
				demonstrate_full_feature_set()
			KEY_3:
				print("\n--- Resetting all progress ---")
				game_modes.reset_all_modes()
				print("All progress reset!")
			KEY_4:
				print("\n--- Mode status ---")
				game_modes.print_mode_status()
			KEY_5:
				print("\n--- Unlocking New Game Plus ---")
				game_modes.unlock_new_game_plus()
			KEY_6:
				print("\n--- Testing daily challenge ---")
				test_daily_challenge()

func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		print("\nControls:")
		print("Press 1 - Run all tests")
		print("Press 2 - Demonstrate features")
		print("Press 3 - Reset all progress")
		print("Press 4 - Show mode status")
		print("Press 5 - Unlock New Game Plus")
		print("Press 6 - Test daily challenge")