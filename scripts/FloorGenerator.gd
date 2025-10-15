extends Node
class_name FloorGenerator

## Enhanced floor generation with room types, hazards, and special features
## Includes performance optimization modes for better frame rates

enum RoomType {
	EMPTY = 0,
	FLOOR = 1,
	EXIT = 2,
	BOSS = 3,
	MERCHANT = 4,
	TREASURE = 5,
	REST = 6,
	TRAP = 7,
	WATER = 8,
	MOVING_WALL = 9
}

# Performance optimization settings
static var fast_mode := GameConstants.PERFORMANCE_MODE_ENABLED
static var complexity_reduction := 0.0  # 0.0 = full complexity, 1.0 = minimal complexity
static var max_generation_time_ms := GameConstants.MAX_GENERATION_TIME_MS

static func generate_floor_layout(floor_number: int, width: int, height: int) -> Dictionary:
	var start_time := Time.get_ticks_msec()
	
	var layout := {
		"map": [],
		"special_rooms": {},
		"rule_mods": {},
		"hazards": [],
		"merchant_location": null,
		"treasure_rooms": [],
		"generation_time_ms": 0
	}
	
	# Initialize map with walls
	layout["map"] = []
	for y in range(height):
		var row := []
		for x in range(width):
			row.append(RoomType.EMPTY)
		layout["map"].append(row)
	
	# Use fast generation if performance mode is enabled
	if fast_mode:
		_generate_fast_floor(layout, width, height, floor_number)
	else:
		# Generate based on floor type
		if floor_number == 1:
			_generate_intro_floor(layout, width, height)
        elif floor_number == GameConstants.MAX_FLOORS:
            _generate_final_floor(layout, width, height)
        elif floor_number % GameConstants.BOSS_FLOOR_FREQUENCY == 0: # Boss floors at regular intervals
            _generate_boss_floor(layout, width, height, floor_number)
		else:
			_generate_standard_floor(layout, width, height, floor_number)
		
		# Add floor-specific rule modifiers (skip in fast mode)
		if Time.get_ticks_msec() - start_time < max_generation_time_ms:
			_apply_floor_rules(layout, floor_number)
		
		# Add environmental hazards (reduce complexity if needed)
		if Time.get_ticks_msec() - start_time < max_generation_time_ms:
			_add_environmental_features(layout, floor_number, width, height)
	
	# Record generation time
	layout["generation_time_ms"] = Time.get_ticks_msec() - start_time
	
	return layout

static func _generate_intro_floor(layout: Dictionary, width: int, height: int) -> void:
	var center_x := width / 2
	var center_y := height / 2
	var map: Array = layout["map"]
	
	# Create a simple cross pattern for the tutorial
	for x in range(center_x - 3, center_x + 4):
		if x >= 0 and x < width:
			map[center_y][x] = RoomType.FLOOR
	
	for y in range(center_y - 3, center_y + 4):
		if y >= 0 and y < height:
			map[y][center_x] = RoomType.FLOOR
	
	# Add exit at the end
	map[center_y][width - 2] = RoomType.EXIT
	
	# Add a merchant for tutorial
	map[center_y - 1][center_x + 2] = RoomType.MERCHANT
	layout["merchant_location"] = Vector2i(center_x + 2, center_y - 1)

static func _generate_final_floor(layout: Dictionary, width: int, height: int) -> void:
	var center_x := width / 2
	var center_y := height / 2
	var map: Array = layout["map"]
	
	# Create a grand chamber layout
	for y in range(center_y - 4, center_y + 5):
		for x in range(center_x - 6, center_x + 7):
			if y >= 0 and y < height and x >= 0 and x < width:
				map[y][x] = RoomType.FLOOR
	
	# Boss room at the center
	map[center_y][center_x] = RoomType.BOSS
	layout["special_rooms"]["boss"] = Vector2i(center_x, center_y)
	
	# Final exit
	map[center_y][width - 1] = RoomType.EXIT

static func _generate_boss_floor(layout: Dictionary, width: int, height: int, floor_number: int) -> void:
	var center_x := width / 2
	var center_y := height / 2
	var map: Array = layout["map"]
	
	# Create paths leading to boss room
	# Horizontal path
	for x in range(1, width - 1):
		map[center_y][x] = RoomType.FLOOR
	
	# Vertical path
	for y in range(1, height - 1):
		map[y][center_x] = RoomType.FLOOR
	
	# Boss room
	var boss_x := center_x + Config.instance.rng.randi_range(-2, 2)
	var boss_y := center_y + Config.instance.rng.randi_range(-2, 2)
	boss_x = clamp(boss_x, 1, width - 2)
	boss_y = clamp(boss_y, 1, height - 2)
	
	map[boss_y][boss_x] = RoomType.BOSS
	layout["special_rooms"]["boss"] = Vector2i(boss_x, boss_y)
	
	# Exit
	map[height - 2][width - 2] = RoomType.EXIT
	
	# Add some treasure rooms
	_add_treasure_rooms(layout, width, height, 2)

static func _generate_standard_floor(layout: Dictionary, width: int, height: int, floor_number: int) -> void:
	var center_x := width / 2
	var center_y := height / 2
	var map: Array = layout["map"]
	
	# Create main pathways
	# Central cross
	for x in range(width):
		map[center_y][x] = RoomType.FLOOR
	for y in range(height):
		map[y][center_x] = RoomType.FLOOR
	
    # Add branch paths based on floor complexity (reduced if optimizing)
    var base_complexity := min(floor_number / GameConstants.COMPLEXITY_BASE_DIVISOR, GameConstants.MAX_BASE_COMPLEXITY)
    var adjusted_complexity := int(base_complexity * (1.0 - complexity_reduction))
    for i in range(adjusted_complexity):
        _add_random_branch(map, width, height)
	
    # Add special rooms based on floor
    if floor_number >= 3:
        # Reduce chance to spawn merchant if optimizing
        var merchant_chance = GameConstants.MERCHANT_BASE_CHANCE * (1.0 - complexity_reduction)
        if Config.instance and Config.instance.rng and Config.instance.rng.randf() < merchant_chance:
            _add_merchant_room(layout, width, height)
	
	if floor_number >= 5:
		# Reduce treasure room count under optimization
		var base_count := 1 + floor_number / 8
		var adjusted_count := max(0, int(round(base_count * (1.0 - complexity_reduction))))
		if adjusted_count > 0:
			_add_treasure_rooms(layout, width, height, adjusted_count)
	
    if floor_number >= 7:
        # Chance to skip rest room if optimizing
        var rest_room_chance = GameConstants.REST_ROOM_BASE_CHANCE * (1.0 - complexity_reduction)
        if Config.instance and Config.instance.rng and Config.instance.rng.randf() < rest_room_chance:
            _add_rest_room(layout, width, height)
	
	# Exit room
	map[height - 2][width - 2] = RoomType.EXIT

static func _add_random_branch(map: Array, width: int, height: int) -> void:
	var start_x := Config.instance.rng.randi_range(1, width - 2)
	var start_y := Config.instance.rng.randi_range(1, height - 2)
	
	# Only branch from existing floor tiles
	if map[start_y][start_x] != RoomType.FLOOR:
		return
	
    # Validate Config instance before using RNG
    if not Config.instance or not Config.instance.rng:
        push_warning("Config.instance.rng not available for branch generation")
        return
    
    var direction := Config.instance.rng.randi_range(0, 3)
    var length := Config.instance.rng.randi_range(GameConstants.MIN_BRANCH_LENGTH, GameConstants.MAX_BRANCH_LENGTH)
	
	var dx := 0
	var dy := 0
	
	match direction:
		0: dx = 1  # Right
		1: dx = -1 # Left
		2: dy = 1  # Down
		3: dy = -1 # Up
	
	var x := start_x
	var y := start_y
	
	for i in range(length):
		x += dx
		y += dy
		
		if x < 0 or x >= width or y < 0 or y >= height:
			break
		
		map[y][x] = RoomType.FLOOR

static func _add_merchant_room(layout: Dictionary, width: int, height: int) -> void:
	var map: Array = layout["map"]
	
	# Find a suitable location for merchant
	var attempts := 20
	while attempts > 0:
		var x := Config.instance.rng.randi_range(1, width - 2)
		var y := Config.instance.rng.randi_range(1, height - 2)
		
		# Must be adjacent to a floor tile but not on one
		if map[y][x] == RoomType.EMPTY:
			var adjacent_floor := false
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					if dx == 0 and dy == 0:
						continue
					var check_x := x + dx
					var check_y := y + dy
					if check_x >= 0 and check_x < width and check_y >= 0 and check_y < height:
						if map[check_y][check_x] == RoomType.FLOOR:
							adjacent_floor = true
							break
				if adjacent_floor:
					break
			
			if adjacent_floor:
				map[y][x] = RoomType.MERCHANT
				layout["merchant_location"] = Vector2i(x, y)
				break
		
		attempts -= 1

static func _add_treasure_rooms(layout: Dictionary, width: int, height: int, count: int) -> void:
	var map: Array = layout["map"]
	
	for i in range(count):
		var attempts := 15
		while attempts > 0:
			var x := Config.instance.rng.randi_range(1, width - 2)
			var y := Config.instance.rng.randi_range(1, height - 2)
			
			if map[y][x] == RoomType.EMPTY:
				# Check if there's a path nearby
				var near_path := false
				for dx in range(-2, 3):
					for dy in range(-2, 3):
						var check_x := x + dx
						var check_y := y + dy
						if check_x >= 0 and check_x < width and check_y >= 0 and check_y < height:
							if map[check_y][check_x] == RoomType.FLOOR:
								near_path = true
								break
					if near_path:
						break
				
				if near_path:
					map[y][x] = RoomType.TREASURE
					layout["treasure_rooms"].append(Vector2i(x, y))
					break
			
			attempts -= 1

static func _add_rest_room(layout: Dictionary, width: int, height: int) -> void:
	var map: Array = layout["map"]
	
	var attempts := 10
	while attempts > 0:
		var x := Config.instance.rng.randi_range(2, width - 3)
		var y := Config.instance.rng.randi_range(2, height - 3)
		
		if map[y][x] == RoomType.FLOOR:
			map[y][x] = RoomType.REST
			layout["special_rooms"]["rest"] = Vector2i(x, y)
			break
		
		attempts -= 1

static func _apply_floor_rules(layout: Dictionary, floor_number: int) -> void:
	var rules := {}
	
	# Water levels (floors 4, 8, 12, 16)
	if floor_number % 4 == 0:
		rules["water"] = {
			"speed_penalty": 0.5,
			"breath_turns": 3,
			"damage_per_turn": 1
		}
		_add_water_tiles(layout)
	
	# Moving walls (floors 6, 12, 18)
	if floor_number % 6 == 0:
		rules["moving_walls"] = {
			"movement_chance": 0.1,
			"damage_on_collision": 5
		}
	
	# Noise meter (floors 7+)
	if floor_number >= 7:
		rules["noise_meter"] = {
			"threshold": max(3, 10 - floor_number / 2),
			"penalty": "extra_encounters"
		}
	
	# Environmental hazards increase with depth
	if floor_number >= 10:
		rules["toxic_atmosphere"] = {
			"damage_per_turn": 1,
			"resistance_items": ["Filter Mask", "Air Filter"]
		}
	
	layout["rule_mods"] = rules

static func _add_water_tiles(layout: Dictionary) -> void:
	var map: Array = layout["map"]
	var height := map.size()
	var width := map[0].size() if height > 0 else 0
	
	# Convert some floor tiles to water
	for y in range(height):
		for x in range(width):
			if map[y][x] == RoomType.FLOOR:
				if Config.instance.rng.randf() < 0.2: # 20% chance
					map[y][x] = RoomType.WATER

static func _add_environmental_features(layout: Dictionary, floor_number: int, width: int, height: int) -> void:
	var hazards := []
	
	# Trap chance increases with depth but reduced under optimization
	var base_trap_chance := Config.instance.getf("trap_chance", 0.1) + (floor_number * 0.01)
	var trap_chance := base_trap_chance * (1.0 - complexity_reduction * 0.7)
	
	# Skip hazard generation entirely if complexity is very high
	if complexity_reduction >= 0.8:
		layout["hazards"] = hazards
		return
	
	var map: Array = layout["map"]
	# Reduce iterations with complexity reduction - sample fewer tiles
	var step_size := max(1, int(1 + complexity_reduction * 3))
	
	for y in range(0, height, step_size):
		for x in range(0, width, step_size):
			if map[y][x] == RoomType.FLOOR:
				if Config.instance.rng.randf() < trap_chance:
					var trap := {
						"type": _get_random_trap_type(floor_number),
						"position": Vector2i(x, y),
						"triggered": false
					}
					hazards.append(trap)
	
	layout["hazards"] = hazards

static func _get_random_trap_type(floor_number: int) -> String:
	var trap_types := ["spike", "poison_dart", "net"]
	
	# Add more dangerous traps on deeper floors
	if floor_number >= 5:
		trap_types.append("explosive")
		trap_types.append("teleport")
	
	if floor_number >= 10:
		trap_types.append("curse")
		trap_types.append("drain")
	
	return trap_types[Config.instance.rng.randi() % trap_types.size()]

static func get_room_type_name(room_type: int) -> String:
	match room_type:
		RoomType.EMPTY:
			return "Wall"
		RoomType.FLOOR:
			return "Floor"
		RoomType.EXIT:
			return "Exit"
		RoomType.BOSS:
			return "Boss Room"
		RoomType.MERCHANT:
			return "Merchant"
		RoomType.TREASURE:
			return "Treasure Room"
		RoomType.REST:
			return "Rest Area"
		RoomType.TRAP:
			return "Trapped Room"
		RoomType.WATER:
			return "Flooded Area"
		RoomType.MOVING_WALL:
			return "Unstable Room"
		_:
			return "Unknown"

static func can_move_to_room(room_type: int, player_data: Dictionary) -> bool:
	match room_type:
		RoomType.EMPTY:
			return false
		RoomType.WATER:
			# Check if player has water breathing
			var equipped := player_data.get("equipped", {})
			return equipped.has("trinket") and equipped["trinket"].get("effect", "") == "water_breathing"
		_:
			return true

static func get_room_encounter_chance(room_type: int, floor_number: int) -> float:
	var base_chance := 0.2 + (floor_number * 0.01)
	
	match room_type:
		RoomType.FLOOR:
			return base_chance
		RoomType.TREASURE:
			return 0.4 # Higher encounter chance in treasure rooms
		RoomType.WATER:
			return base_chance * 1.5 # Aquatic creatures
		RoomType.REST:
			return 0.0 # Safe zones
		RoomType.MERCHANT:
			return 0.0 # Safe zones
		_:
			return base_chance

static func apply_room_effects(room_type: int, player_data: Dictionary, floor_rules: Dictionary) -> Dictionary:
	var effects := {"messages": [], "status_changes": {}}
	
	match room_type:
		RoomType.WATER:
			if floor_rules.has("water"):
				var water_rules := floor_rules["water"]
				# Apply speed penalty or damage
				if not player_data.get("equipped", {}).has("trinket") or player_data["equipped"]["trinket"].get("effect", "") != "water_breathing":
					effects["messages"].append("You struggle in the deep water!")
					effects["status_changes"]["movement_penalty"] = water_rules.get("speed_penalty", 0.5)
		
		RoomType.REST:
			# Heal player slightly
			var heal := 2 + Config.instance.rng.randi_range(0, 3)
			var max_hp := player_data.get("max_hp", 20)
			var current_hp := player_data.get("hp", 0)
			var actual_heal := min(heal, max_hp - current_hp)
			
			if actual_heal > 0:
				effects["messages"].append("You rest and recover %d HP" % actual_heal)
				effects["status_changes"]["hp"] = current_hp + actual_heal
		
		RoomType.TREASURE:
			effects["messages"].append("You sense hidden treasures nearby...")
			# Treasure room effects handled by main game logic
	
	return effects

# Performance optimization methods
static func _generate_fast_floor(layout: Dictionary, width: int, height: int, floor_number: int) -> void:
	"""Fast generation mode with minimal complexity for better performance"""
	var map: Array = layout["map"]
	
	# Simple corridor layout - just horizontal and vertical paths
	var center_x := width / 2
	var center_y := height / 2
	
	# Main horizontal corridor
	for x in range(width):
		map[center_y][x] = RoomType.FLOOR
	
	# Main vertical corridor  
	for y in range(height):
		map[y][center_x] = RoomType.FLOOR
	
	# Add only essential rooms
	map[height - 1][width - 1] = RoomType.EXIT
	
	# Add minimal special rooms based on floor
	if floor_number % 6 == 0:  # Boss floors
		map[center_y][center_x] = RoomType.BOSS
		layout["special_rooms"]["boss"] = Vector2i(center_x, center_y)
	
	if floor_number >= 5 and floor_number % 3 == 0:  # Reduced merchant frequency
		var merchant_x := center_x + 2
		var merchant_y := center_y - 1
		if merchant_x < width and merchant_y >= 0:
			map[merchant_y][merchant_x] = RoomType.MERCHANT
			layout["merchant_location"] = Vector2i(merchant_x, merchant_y)

static func enable_fast_mode() -> void:
	"""Enable fast generation mode for performance"""
	fast_mode = true
	print("FloorGenerator: Fast mode enabled")

static func disable_fast_mode() -> void:
	"""Disable fast generation mode"""
	fast_mode = false
	print("FloorGenerator: Fast mode disabled")

static func set_complexity_reduction(reduction: float) -> void:
	"""Set complexity reduction factor (0.0 = full, 1.0 = minimal)"""
	complexity_reduction = clamp(reduction, 0.0, 1.0)
	print("FloorGenerator: Complexity reduction set to %.1f" % complexity_reduction)

static func set_max_generation_time(time_ms: int) -> void:
	"""Set maximum time to spend on floor generation"""
	max_generation_time_ms = max(10, time_ms)  # Minimum 10ms
	print("FloorGenerator: Max generation time set to %dms" % max_generation_time_ms)

static func get_performance_info() -> Dictionary:
	"""Get current performance settings"""
	return {
		"fast_mode": fast_mode,
		"complexity_reduction": complexity_reduction,
		"max_generation_time_ms": max_generation_time_ms
	}
