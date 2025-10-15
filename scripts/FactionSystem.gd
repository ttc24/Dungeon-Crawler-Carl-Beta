extends Node
class_name FactionSystem

## Faction system based on the Dungeon Crawler Carl universe
## Includes AI Overlords, Human Resistance, Crawler Guild, and other factions

signal faction_reputation_changed(faction_id: String, old_rep: int, new_rep: int)
signal faction_unlocked(faction_id: String)
signal faction_reward_earned(faction_id: String, reward: Dictionary)

enum FactionAlignment {
	HOSTILE = -2,
	UNFRIENDLY = -1,
	NEUTRAL = 0,
	FRIENDLY = 1,
	ALLIED = 2
}

const FACTION_DATA := {
	"ai_overlords": {
		"name": "AI Overlords",
		"description": "The powerful AI entities running the dungeon show. They view humans as entertainment.",
		"alignment": FactionAlignment.NEUTRAL,
		"unlocked_at_floor": 1,
		"reputation_levels": {
			-100: "Targeted for Termination",
			-50: "Marked for Extra Difficulty",
			-25: "Disfavored",
			0: "Neutral Entertainment",
			25: "Amusing Specimen",
			50: "Favored Contestant",
			75: "Star Performer",
			100: "Prime Entertainment"
		},
		"rewards": {
			25: {"type": "item", "id": "AI_favor_token", "name": "AI Favor Token"},
			50: {"type": "modifier", "effect": "better_loot_drops", "value": 0.15},
			75: {"type": "ability", "id": "ai_insight", "name": "AI Tactical Insight"},
			100: {"type": "item", "id": "overlord_blessing", "name": "Overlord's Blessing"}
		}
	},
	"human_resistance": {
		"name": "Human Resistance",
		"description": "Underground network of humans trying to survive and fight back against the system.",
		"alignment": FactionAlignment.FRIENDLY,
		"unlocked_at_floor": 3,
		"reputation_levels": {
			-100: "Traitor to Humanity",
			-50: "Suspected Collaborator",
			-25: "Distrusted",
			0: "Unknown Human",
			25: "Trusted Survivor",
			50: "Resistance Fighter",
			75: "Cell Leader",
			100: "Liberation Hero"
		},
		"rewards": {
			25: {"type": "item", "id": "resistance_comm", "name": "Resistance Communicator"},
			50: {"type": "modifier", "effect": "human_ally_buffs", "value": 0.2},
			75: {"type": "ability", "id": "resistance_network", "name": "Resistance Intel Network"},
			100: {"type": "item", "id": "freedom_blade", "name": "Blade of Human Freedom"}
		}
	},
	"crawler_guild": {
		"name": "Crawler Guild",
		"description": "Professional organization of experienced dungeon crawlers sharing knowledge and resources.",
		"alignment": FactionAlignment.FRIENDLY,
		"unlocked_at_floor": 5,
		"reputation_levels": {
			-100: "Guild Pariah",
			-50: "Blacklisted Crawler",
			-25: "Untrusted Novice",
			0: "Independent Crawler",
			25: "Guild Associate",
			50: "Guild Member",
			75: "Guild Veteran",
			100: "Guild Master"
		},
		"rewards": {
			25: {"type": "modifier", "effect": "merchant_discount", "value": 0.1},
			50: {"type": "ability", "id": "guild_knowledge", "name": "Guild Dungeon Knowledge"},
			75: {"type": "item", "id": "guild_seal", "name": "Guild Master's Seal"},
			100: {"type": "modifier", "effect": "all_stats_bonus", "value": 5}
		}
	},
	"earth_refugees": {
		"name": "Earth Refugees",
		"description": "Fellow survivors from Earth struggling to adapt to dungeon life.",
		"alignment": FactionAlignment.FRIENDLY,
		"unlocked_at_floor": 2,
		"reputation_levels": {
			-100: "Abandoned Them",
			-50: "Selfish Survivor",
			-25: "Indifferent",
			0: "Fellow Refugee",
			25: "Helper",
			50: "Community Leader",
			75: "Refugee Champion",
			100: "Hope of Earth"
		},
		"rewards": {
			25: {"type": "item", "id": "earth_memento", "name": "Precious Earth Memento"},
			50: {"type": "modifier", "effect": "group_healing", "value": 0.15},
			75: {"type": "ability", "id": "earth_bond", "name": "Bond of Earth"},
			100: {"type": "item", "id": "earth_legacy", "name": "Legacy of Earth"}
		}
	},
	"dungeon_natives": {
		"name": "Dungeon Natives",
		"description": "Intelligent creatures born and raised in the dungeon depths.",
		"alignment": FactionAlignment.NEUTRAL,
		"unlocked_at_floor": 7,
		"reputation_levels": {
			-100: "Surface Scum",
			-50: "Unwelcome Intruder",
			-25: "Tolerated Outsider",
			0: "Unknown Surface Dweller",
			25: "Respected Visitor",
			50: "Honored Guest",
			75: "Adopted Kin",
			100: "Native Soul"
		},
		"rewards": {
			25: {"type": "modifier", "effect": "native_language", "value": 1},
			50: {"type": "ability", "id": "dungeon_sense", "name": "Native Dungeon Sense"},
			75: {"type": "item", "id": "native_charm", "name": "Native Protection Charm"},
			100: {"type": "modifier", "effect": "dungeon_mastery", "value": 0.25}
		}
	},
	"corporate_sponsors": {
		"name": "Corporate Sponsors",
		"description": "Mega-corporations betting on and sponsoring crawler performance.",
		"alignment": FactionAlignment.NEUTRAL,
		"unlocked_at_floor": 6,
		"reputation_levels": {
			-100: "Bad Investment",
			-50: "Liability",
			-25: "Poor Performer",
			0: "Unknown Quantity",
			25: "Promising Asset",
			50: "Valued Performer",
			75: "Star Athlete",
			100: "Corporate Champion"
		},
		"rewards": {
			25: {"type": "item", "id": "sponsor_gear", "name": "Sponsored Equipment"},
			50: {"type": "modifier", "effect": "gold_bonus", "value": 0.25},
			75: {"type": "ability", "id": "corporate_backing", "name": "Corporate Support"},
			100: {"type": "item", "id": "executive_package", "name": "Executive Sponsor Package"}
		}
	}
}

var faction_reputations: Dictionary = {}
var unlocked_factions: Array[String] = []
var earned_rewards: Dictionary = {}

func _ready() -> void:
	# Initialize default reputations
	for faction_id in FACTION_DATA.keys():
		faction_reputations[faction_id] = 0
		earned_rewards[faction_id] = []

func unlock_faction_by_floor(floor: int) -> void:
	"""Unlock factions based on floor progression"""
	for faction_id in FACTION_DATA.keys():
		var faction_data = FACTION_DATA[faction_id]
		if floor >= faction_data.unlocked_at_floor and faction_id not in unlocked_factions:
			unlocked_factions.append(faction_id)
			emit_signal("faction_unlocked", faction_id)
			print("Unlocked faction: %s" % faction_data.name)

func change_reputation(faction_id: String, amount: int, reason: String = "") -> void:
	"""Change reputation with a faction"""
	if not FACTION_DATA.has(faction_id):
		push_error("Unknown faction: " + faction_id)
		return
	
	var old_rep = faction_reputations.get(faction_id, 0)
	var new_rep = clamp(old_rep + amount, -100, 100)
	faction_reputations[faction_id] = new_rep
	
	emit_signal("faction_reputation_changed", faction_id, old_rep, new_rep)
	
	# Check for reputation rewards
	_check_reputation_rewards(faction_id, old_rep, new_rep)
	
	var faction_name = FACTION_DATA[faction_id].name
	var change_text = "+%d" % amount if amount > 0 else str(amount)
	print("Reputation with %s: %s (%d -> %d)" % [faction_name, change_text, old_rep, new_rep])
	if reason:
		print("Reason: %s" % reason)

func _check_reputation_rewards(faction_id: String, old_rep: int, new_rep: int) -> void:
	"""Check if player has earned any new reputation rewards"""
	var faction_data = FACTION_DATA[faction_id]
	var rewards = faction_data.get("rewards", {})
	
	for threshold in rewards.keys():
		var threshold_int = int(threshold)
		if old_rep < threshold_int and new_rep >= threshold_int:
			var reward = rewards[threshold]
			if threshold not in earned_rewards[faction_id]:
				earned_rewards[faction_id].append(threshold)
				emit_signal("faction_reward_earned", faction_id, reward)
				print("Earned reputation reward from %s: %s" % [faction_data.name, reward.name])

func get_reputation(faction_id: String) -> int:
	"""Get current reputation with a faction"""
	return faction_reputations.get(faction_id, 0)

func get_reputation_level(faction_id: String) -> String:
	"""Get the reputation level description"""
	if not FACTION_DATA.has(faction_id):
		return "Unknown"
	
	var rep = get_reputation(faction_id)
	var levels = FACTION_DATA[faction_id].reputation_levels
	
	# Find the highest threshold we meet
	var current_level = levels[0]  # Default to lowest
	for threshold in levels.keys():
		var threshold_int = int(threshold)
		if rep >= threshold_int:
			current_level = levels[threshold]
	
	return current_level

func get_alignment(faction_id: String) -> FactionAlignment:
	"""Get faction's base alignment"""
	if not FACTION_DATA.has(faction_id):
		return FactionAlignment.NEUTRAL
	
	return FACTION_DATA[faction_id].alignment

func is_faction_unlocked(faction_id: String) -> bool:
	"""Check if faction is unlocked"""
	return faction_id in unlocked_factions

func get_unlocked_factions() -> Array[String]:
	"""Get list of unlocked factions"""
	return unlocked_factions.duplicate()

func get_faction_info(faction_id: String) -> Dictionary:
	"""Get comprehensive faction information"""
	if not FACTION_DATA.has(faction_id):
		return {}
	
	var info = FACTION_DATA[faction_id].duplicate()
	info["current_reputation"] = get_reputation(faction_id)
	info["reputation_level"] = get_reputation_level(faction_id)
	info["is_unlocked"] = is_faction_unlocked(faction_id)
	info["earned_rewards"] = earned_rewards.get(faction_id, [])
	
	return info

# Story-specific faction events
func handle_story_event(event: String, floor: int, context: Dictionary = {}) -> void:
	"""Handle story events that affect faction reputation"""
	match event:
		"floor_completed":
			_handle_floor_completion(floor, context)
		"boss_defeated":
			_handle_boss_defeat(floor, context)
		"merchant_interaction":
			_handle_merchant_interaction(context)
		"refugee_helped":
			change_reputation("earth_refugees", 5, "Helped fellow refugees")
		"refugee_abandoned":
			change_reputation("earth_refugees", -10, "Abandoned refugees in need")
		"ai_amused":
			change_reputation("ai_overlords", 3, "Provided entertainment")
		"ai_disappointed":
			change_reputation("ai_overlords", -5, "Boring performance")
		"resistance_contact":
			change_reputation("human_resistance", 2, "Made contact with resistance")
		"corporate_performance":
			var performance = context.get("performance", "average")
			match performance:
				"excellent":
					change_reputation("corporate_sponsors", 8, "Excellent performance metrics")
				"good":
					change_reputation("corporate_sponsors", 5, "Good performance")
				"poor":
					change_reputation("corporate_sponsors", -3, "Poor performance")

func _handle_floor_completion(floor: int, context: Dictionary) -> void:
	"""Handle reputation changes for completing floors"""
	var performance = context.get("performance", "normal")
	
	# AI Overlords always gain some entertainment value
	change_reputation("ai_overlords", 2, "Completed floor %d" % floor)
	
	# Corporate sponsors care about efficiency
	if performance == "fast":
		change_reputation("corporate_sponsors", 3, "Efficient floor completion")
	elif performance == "thorough":
		change_reputation("crawler_guild", 2, "Thorough exploration")

func _handle_boss_defeat(floor: int, context: Dictionary) -> void:
	"""Handle reputation changes for boss defeats"""
	var style = context.get("defeat_style", "normal")
	
	change_reputation("ai_overlords", 5, "Defeated floor %d boss" % floor)
	change_reputation("crawler_guild", 3, "Demonstrated crawler skills")
	
	if style == "heroic":
		change_reputation("human_resistance", 4, "Heroic boss victory")
		change_reputation("earth_refugees", 3, "Inspiring victory")
	elif style == "brutal":
		change_reputation("ai_overlords", 3, "Brutal entertainment")
		change_reputation("dungeon_natives", -2, "Excessive violence")

func _handle_merchant_interaction(context: Dictionary) -> void:
	"""Handle merchant-related reputation changes"""
	var interaction = context.get("type", "trade")
	
	match interaction:
		"fair_trade":
			change_reputation("crawler_guild", 1, "Fair trading practices")
		"generous":
			change_reputation("earth_refugees", 2, "Generous to fellow survivors")
		"shrewd_bargain":
			change_reputation("corporate_sponsors", 1, "Good business sense")

func save_faction_data() -> Dictionary:
	"""Save faction system state"""
	return {
		"reputations": faction_reputations,
		"unlocked_factions": unlocked_factions,
		"earned_rewards": earned_rewards
	}

func load_faction_data(data: Dictionary) -> void:
	"""Load faction system state"""
	faction_reputations = data.get("reputations", {})
	unlocked_factions = data.get("unlocked_factions", [])
	earned_rewards = data.get("earned_rewards", {})
	
	# Initialize missing factions
	for faction_id in FACTION_DATA.keys():
		if not faction_reputations.has(faction_id):
			faction_reputations[faction_id] = 0
		if not earned_rewards.has(faction_id):
			earned_rewards[faction_id] = []