extends Node
class_name Inventory

## Comprehensive inventory and equipment system

signal inventory_changed
signal equipment_changed

const MAX_INVENTORY_SIZE := 20

static func initialize_player_inventory(player: Dictionary) -> void:
	if not player.has("inventory"):
		player["inventory"] = []
	if not player.has("equipped"):
		player["equipped"] = {}
	if not player.has("level"):
		player["level"] = 1
	if not player.has("max_hp"):
		player["max_hp"] = player.get("hp", 20)

static func add_item(player: Dictionary, item: Dictionary) -> bool:
	if not player.has("inventory"):
		player["inventory"] = []
	
	var inventory: Array = player["inventory"]
	
	# Check if inventory is full
	if inventory.size() >= MAX_INVENTORY_SIZE:
		return false
	
	# Add item with unique ID for tracking
	var new_item := item.duplicate(true)
	new_item["id"] = generate_item_id()
	
	inventory.append(new_item)
	return true

static func remove_item(player: Dictionary, item_id: String) -> Dictionary:
	var inventory: Array = player.get("inventory", [])
	
	for i in range(inventory.size()):
		if inventory[i].get("id", "") == item_id:
			return inventory.pop_at(i)
	
	return {}

static func equip_item(player: Dictionary, item_id: String) -> bool:
	var inventory: Array = player.get("inventory", [])
	var equipped: Dictionary = player.get("equipped", {})
	
	# Find item in inventory
	var item_to_equip: Dictionary = {}
	var item_index := -1
	
	for i in range(inventory.size()):
		if inventory[i].get("id", "") == item_id:
			item_to_equip = inventory[i]
			item_index = i
			break
	
	if item_to_equip.is_empty():
		return false
	
	var item_type := item_to_equip.get("type", "").to_lower()
	var slot := ""
	
	# Determine equipment slot
	match item_type:
		"weapon":
			slot = "weapon"
		"armor":
			slot = "armor"
		"trinket":
			slot = "trinket"
		_:
			return false # Not equippable
	
	# Unequip current item in slot if exists
	if equipped.has(slot):
		var unequipped_item := equipped[slot]
		inventory.append(unequipped_item)
	
	# Equip new item
	equipped[slot] = item_to_equip
	inventory.remove_at(item_index)
	
	# Recalculate stats
	_recalculate_stats(player)
	
	return true

static func unequip_item(player: Dictionary, slot: String) -> bool:
	var equipped: Dictionary = player.get("equipped", {})
	var inventory: Array = player.get("inventory", [])
	
	if not equipped.has(slot):
		return false
	
	if inventory.size() >= MAX_INVENTORY_SIZE:
		return false # Inventory full
	
	var unequipped_item := equipped[slot]
	inventory.append(unequipped_item)
	equipped.erase(slot)
	
	# Recalculate stats
	_recalculate_stats(player)
	
	return true

static func use_consumable(player: Dictionary, item_id: String) -> Dictionary:
	var result := {"success": false, "message": ""}
	var inventory: Array = player.get("inventory", [])
	
	# Find item
	var item: Dictionary = {}
	var item_index := -1
	
	for i in range(inventory.size()):
		if inventory[i].get("id", "") == item_id:
			item = inventory[i]
			item_index = i
			break
	
	if item.is_empty():
		result["message"] = "Item not found"
		return result
	
	if item.get("type", "") != "Item":
		result["message"] = "Item is not consumable"
		return result
	
	# Apply item effects
	var item_name := item.get("name", "Unknown Item")
	match item_name:
		"Health Potion":
			var heal_amount := 20
			var max_hp := player.get("max_hp", 20)
			var current_hp := player.get("hp", 0)
			var actual_heal := min(heal_amount, max_hp - current_hp)
			
			player["hp"] = current_hp + actual_heal
			result["success"] = true
			result["message"] = "Healed %d HP" % actual_heal
			
		"Scent-mask Spray":
			var status_effects := player.get("status_effects", {})
			if status_effects.has("blood_torrent"):
				status_effects.erase("blood_torrent")
				result["success"] = true
				result["message"] = "Blood scent masked"
			else:
				result["message"] = "No blood scent to mask"
				
		"Anti-Nausea Draught":
			var status_effects := player.get("status_effects", {})
			if status_effects.has("compression_sickness"):
				status_effects.erase("compression_sickness")
				result["success"] = true
				result["message"] = "Compression sickness cured"
			else:
				result["message"] = "No compression sickness to cure"
				
		_:
			result["message"] = "Unknown consumable effect"
	
	# Remove item if successfully used
	if result["success"]:
		inventory.remove_at(item_index)
	
	return result

static func get_item_tooltip(item: Dictionary) -> String:
	var tooltip := ""
	var name := item.get("name", "Unknown Item")
	var description := item.get("description", "")
	var type := item.get("type", "")
	var rarity := item.get("rarity", "common")
	
	tooltip += "[color=white][b]%s[/b][/color]\n" % name
	tooltip += "[color=gray]%s[/color]\n" % type
	
	# Rarity color
	var rarity_color := "white"
	match rarity:
		"common":
			rarity_color = "gray"
		"uncommon":
			rarity_color = "green"
		"rare":
			rarity_color = "blue"
		"epic":
			rarity_color = "purple"
		"legendary":
			rarity_color = "orange"
	
	tooltip += "[color=%s]%s[/color]\n\n" % [rarity_color, rarity.capitalize()]
	
	if description != "":
		tooltip += "%s\n\n" % description
	
	# Stats
	match type:
		"Weapon":
			var min_dmg := item.get("min_damage", 0)
			var max_dmg := item.get("max_damage", 0)
			tooltip += "[color=red]Damage: %d-%d[/color]\n" % [min_dmg, max_dmg]
		"Armor":
			var defense := item.get("defense", 0)
			tooltip += "[color=blue]Defense: +%d[/color]\n" % defense
		"Trinket":
			var effect := item.get("effect", "")
			if effect != "":
				tooltip += "[color=yellow]Effect: %s[/color]\n" % effect
	
	# Price for shop items
	var price := item.get("price", 0)
	if price > 0:
		tooltip += "[color=gold]Price: %d gold[/color]\n" % price
	
	return tooltip

static func get_total_stats(player: Dictionary) -> Dictionary:
	var stats := {
		"hp": player.get("hp", 20),
		"max_hp": player.get("max_hp", 20),
		"attack": player.get("attack", 5),
		"defense": player.get("defense", 2),
		"level": player.get("level", 1),
		"xp": player.get("xp", 0)
	}
	
	var equipped: Dictionary = player.get("equipped", {})
	
	# Add equipment bonuses
	if equipped.has("weapon"):
		var weapon := equipped["weapon"]
		var min_dmg := weapon.get("min_damage", 0)
		var max_dmg := weapon.get("max_damage", 0)
		stats["weapon_damage"] = "%d-%d" % [min_dmg, max_dmg]
	
	if equipped.has("armor"):
		var armor := equipped["armor"]
		stats["defense"] += armor.get("defense", 0)
	
	if equipped.has("trinket"):
		var trinket := equipped["trinket"]
		var effect := trinket.get("effect", "")
		if effect != "":
			stats["trinket_effect"] = effect
	
	return stats

static func _recalculate_stats(player: Dictionary) -> void:
	# This would trigger UI updates in the actual game
	# For now, we'll just ensure stats are consistent
	var base_hp := player.get("max_hp", 20)
	player["hp"] = min(player.get("hp", base_hp), base_hp)

static func generate_item_id() -> String:
	return "item_" + str(Time.get_unix_time_from_system()) + "_" + str(randi())

static func can_equip_item(player: Dictionary, item: Dictionary) -> bool:
	var type := item.get("type", "").to_lower()
	return type in ["weapon", "armor", "trinket"]

static func get_inventory_weight(player: Dictionary) -> int:
	var inventory: Array = player.get("inventory", [])
	return inventory.size()

static func is_inventory_full(player: Dictionary) -> bool:
	return get_inventory_weight(player) >= MAX_INVENTORY_SIZE

static func find_items_by_type(player: Dictionary, item_type: String) -> Array:
	var inventory: Array = player.get("inventory", [])
	var matching_items := []
	
	for item in inventory:
		if item.get("type", "").to_lower() == item_type.to_lower():
			matching_items.append(item)
	
	return matching_items

static func get_equipped_item_names(player: Dictionary) -> Dictionary:
	var equipped: Dictionary = player.get("equipped", {})
	var names := {}
	
	for slot in equipped:
		names[slot] = equipped[slot].get("name", "Unknown")
	
	return names