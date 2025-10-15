extends Node
class_name Shop

## Shop and merchant system

signal shop_transaction_completed(item_name: String, action: String, price: int)

static func create_merchant_encounter(floor: int) -> Dictionary:
	var merchant := {
		"name": "Traveling Merchant",
		"greeting": "Welcome, weary traveler! I have wares if you have coin.",
		"inventory": [],
		"floor": floor
	}
	
	# Generate merchant inventory based on floor
	var item_data := ModLoader.load_json("items.json")
	if typeof(item_data) == TYPE_DICTIONARY:
		var shop_items := item_data.get("shop", [])
		var rare_items := item_data.get("rare", [])
		
		# Add 3-5 common shop items
		var num_common := 3 + Config.instance.rng.randi_range(0, 2)
		for i in range(min(num_common, shop_items.size())):
			var item := shop_items[Config.instance.rng.randi() % shop_items.size()].duplicate(true)
			item["id"] = Inventory.generate_item_id()
			item["merchant_price"] = calculate_buy_price(item, floor)
			merchant["inventory"].append(item)
		
		# Maybe add 1 rare item (20% chance)
		if Config.instance.rng.randf() < 0.2 and not rare_items.is_empty():
			var rare_item := rare_items[Config.instance.rng.randi() % rare_items.size()].duplicate(true)
			rare_item["id"] = Inventory.generate_item_id()
			rare_item["merchant_price"] = calculate_buy_price(rare_item, floor) * 3 # Rare items cost more
			merchant["inventory"].append(rare_item)
	
	return merchant

static func calculate_buy_price(item: Dictionary, floor: int) -> int:
	var base_price := item.get("price", 10)
	var rarity_multiplier := 1.0
	
	match item.get("rarity", "common"):
		"common":
			rarity_multiplier = 1.0
		"uncommon":
			rarity_multiplier = 1.5
		"rare":
			rarity_multiplier = 2.5
		"epic":
			rarity_multiplier = 4.0
		"legendary":
			rarity_multiplier = 7.0
	
	# Prices increase slightly with floor depth
	var floor_multiplier := 1.0 + (floor * 0.1)
	
	return int(base_price * rarity_multiplier * floor_multiplier)

static func calculate_sell_price(item: Dictionary) -> int:
	var buy_price := item.get("merchant_price", item.get("price", 10))
	return max(1, int(buy_price * 0.6)) # Sell for 60% of buy price

static func can_afford_item(player: Dictionary, item: Dictionary) -> bool:
	var gold := player.get("gold", 0)
	var price := item.get("merchant_price", item.get("price", 0))
	return gold >= price

static func buy_item(player: Dictionary, merchant: Dictionary, item_id: String) -> Dictionary:
	var result := {"success": false, "message": ""}
	
	# Find item in merchant inventory
	var merchant_inventory: Array = merchant.get("inventory", [])
	var item: Dictionary = {}
	var item_index := -1
	
	for i in range(merchant_inventory.size()):
		if merchant_inventory[i].get("id", "") == item_id:
			item = merchant_inventory[i]
			item_index = i
			break
	
	if item.is_empty():
		result["message"] = "Item not found in merchant's inventory"
		return result
	
	var price := item.get("merchant_price", item.get("price", 0))
	var player_gold := player.get("gold", 0)
	
	if player_gold < price:
		result["message"] = "Not enough gold! Need %d, have %d" % [price, player_gold]
		return result
	
	if Inventory.is_inventory_full(player):
		result["message"] = "Inventory is full!"
		return result
	
	# Complete transaction
	player["gold"] = player_gold - price
	
	# Remove merchant-specific pricing before adding to player inventory
	var clean_item := item.duplicate(true)
	clean_item.erase("merchant_price")
	
	if Inventory.add_item(player, clean_item):
		merchant_inventory.remove_at(item_index)
		result["success"] = true
		result["message"] = "Purchased %s for %d gold" % [item.get("name", "Unknown"), price]
		result["item"] = clean_item
		result["price"] = price
	else:
		# Refund if add failed somehow
		player["gold"] = player_gold
		result["message"] = "Failed to add item to inventory"
	
	return result

static func sell_item(player: Dictionary, merchant: Dictionary, item_id: String) -> Dictionary:
	var result := {"success": false, "message": ""}
	
	# Find item in player inventory
	var player_inventory: Array = player.get("inventory", [])
	var item: Dictionary = {}
	var item_index := -1
	
	for i in range(player_inventory.size()):
		if player_inventory[i].get("id", "") == item_id:
			item = player_inventory[i]
			item_index = i
			break
	
	if item.is_empty():
		result["message"] = "Item not found in your inventory"
		return result
	
	# Some items can't be sold
	if item.get("no_sell", false):
		result["message"] = "This item cannot be sold"
		return result
	
	var sell_price := calculate_sell_price(item)
	
	# Complete transaction
	var player_gold := player.get("gold", 0)
	player["gold"] = player_gold + sell_price
	player_inventory.remove_at(item_index)
	
	result["success"] = true
	result["message"] = "Sold %s for %d gold" % [item.get("name", "Unknown"), sell_price]
	result["price"] = sell_price
	
	return result

static func get_merchant_dialogue(merchant: Dictionary, interaction_type: String) -> String:
	match interaction_type:
		"greeting":
			var greetings := [
				"Welcome, traveler! Fine wares await!",
				"Looking to trade? I have what you need!",
				"Step right up! Best prices in the dungeon!",
				"Ah, a customer! What catches your eye?",
				"Gold for goods, goods for gold!"
			]
			return greetings[Config.instance.rng.randi() % greetings.size()]
		
		"buy":
			var buy_phrases := [
				"An excellent choice!",
				"That'll serve you well!",
				"Pleasure doing business!",
				"A fine purchase indeed!",
				"May it bring you fortune!"
			]
			return buy_phrases[Config.instance.rng.randi() % buy_phrases.size()]
		
		"sell":
			var sell_phrases := [
				"I'll take that off your hands.",
				"Fair trade, fair trade!",
				"Always buying, always selling!",
				"One adventurer's trash, another's treasure!",
				"Much obliged for the trade!"
			]
			return sell_phrases[Config.instance.rng.randi() % sell_phrases.size()]
		
		"no_gold":
			var no_gold_phrases := [
				"Come back when you've got the coin!",
				"No credit, cash only!",
				"Empty pockets, empty hands!",
				"Gold first, goods second!",
				"I don't run a charity!"
			]
			return no_gold_phrases[Config.instance.rng.randi() % no_gold_phrases.size()]
		
		"farewell":
			var farewells := [
				"Safe travels, friend!",
				"May luck be with you!",
				"Until we meet again!",
				"Watch your step out there!",
				"Come back anytime!"
			]
			return farewells[Config.instance.rng.randi() % farewells.size()]
		
		_:
			return merchant.get("greeting", "Hello there!")

static func should_spawn_merchant(floor: int, room_type: String) -> bool:
	# Merchants appear more often in later floors
	var base_chance := 0.1 + (floor * 0.02)
	
	# Higher chance in special rooms
	if room_type == "hub" or room_type == "rest":
		base_chance *= 2.0
	
	return Config.instance.rng.randf() < base_chance

static func get_merchant_reputation(player: Dictionary) -> String:
	var total_spent := player.get("merchant_gold_spent", 0)
	var total_earned := player.get("merchant_gold_earned", 0)
	var net_spending := total_spent - total_earned
	
	if net_spending >= 500:
		return "Valued Customer"
	elif net_spending >= 200:
		return "Good Customer"
	elif net_spending >= 50:
		return "Regular Customer"
	elif net_spending >= 0:
		return "New Customer"
	else:
		return "Seller"

static func apply_reputation_discount(player: Dictionary, price: int) -> int:
	var reputation := get_merchant_reputation(player)
	var discount := 0.0
	
	match reputation:
		"Valued Customer":
			discount = 0.15 # 15% off
		"Good Customer":
			discount = 0.10 # 10% off
		"Regular Customer":
			discount = 0.05 # 5% off
	
	return max(1, int(price * (1.0 - discount)))

static func initialize_player_gold(player: Dictionary) -> void:
	if not player.has("gold"):
		player["gold"] = 25 # Starting gold
	if not player.has("merchant_gold_spent"):
		player["merchant_gold_spent"] = 0
	if not player.has("merchant_gold_earned"):
		player["merchant_gold_earned"] = 0

static func record_transaction(player: Dictionary, amount: int, is_purchase: bool) -> void:
	if is_purchase:
		player["merchant_gold_spent"] = player.get("merchant_gold_spent", 0) + amount
	else:
		player["merchant_gold_earned"] = player.get("merchant_gold_earned", 0) + amount