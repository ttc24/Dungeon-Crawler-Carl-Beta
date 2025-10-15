extends Node
class_name StoryProgression

## Story progression system connecting floors to Dungeon Crawler Carl narrative beats
## Manages major story moments, character development, and plot reveals

signal story_beat_triggered(beat_id: String, floor: int)
signal character_moment_unlocked(character: String, moment: String)
signal plot_reveal_shown(reveal_id: String)
signal narrative_choice_presented(choice_id: String, options: Array)

const STORY_BEATS := {
	1: {
		"title": "Welcome to Hell",
		"description": "Carl's first steps into the dungeon. Learning the basic rules of survival.",
		"beats": [
			{
				"id": "tutorial_start",
				"title": "The Tutorial",
				"content": "Carl wakes up in a sterile safe room, alone and disoriented. The System interface appears, offering cold comfort and harsh realities about his new existence.",
				"character_moments": ["carl_awakening", "system_introduction"],
				"mechanics_introduced": ["safe_rooms", "system_interface", "basic_movement"]
			}
		]
	},
	2: {
		"title": "The Learning Curve",
		"description": "First real encounters with dungeon dangers and other crawlers.",
		"beats": [
			{
				"id": "first_encounter",
				"title": "Baptism by Fire",
				"content": "Carl faces his first real monsters. The difference between simulation and reality becomes brutally clear.",
				"character_moments": ["carl_first_kill", "survivor_guilt"],
				"mechanics_introduced": ["combat_system", "inventory_management"]
			},
			{
				"id": "other_crawlers",
				"title": "We Are Not Alone", 
				"content": "Meeting other survivors. Some friendly, some not so much. Trust becomes a luxury few can afford.",
				"character_moments": ["social_dynamics", "leadership_emergence"],
				"mechanics_introduced": ["reputation_system", "faction_basics"]
			}
		]
	},
	3: {
		"title": "The Rules of the Game",
		"description": "Understanding the true nature of the dungeon as entertainment.",
		"beats": [
			{
				"id": "ratings_revelation",
				"title": "Show Business",
				"content": "Carl learns that everything is being watched. Performance matters as much as survival. The AI Overlords make their first direct contact.",
				"character_moments": ["ai_first_contact", "performer_realization"],
				"mechanics_introduced": ["viewer_ratings", "ai_reputation", "sponsor_system"]
			},
			{
				"id": "viewer_fascination",
				"title": "The Audience Loves Drama",
				"content": "Carl's unique approach to survival catches the attention of viewers across the galaxy. His unconventional methods and moral choices make for compelling television.",
				"character_moments": ["viewer_appeal", "moral_complexity"],
				"mechanics_introduced": ["viewer_ratings", "moral_choice_system"]
			}
		]
	},
	4: {
		"title": "Corporate Interests",
		"description": "First sponsor offers and the corporate machine behind the show.",
		"beats": [
			{
				"id": "sponsor_offers",
				"title": "Making a Deal",
				"content": "Corporate sponsors begin taking interest. Carl must navigate the complex world of galactic capitalism while staying alive.",
				"character_moments": ["moral_compromises", "pragmatic_choices"],
				"mechanics_introduced": ["sponsor_negotiations", "corporate_reputation"]
			}
		]
	},
	5: {
		"title": "The Crawler Community",
		"description": "Deeper integration with other survivors and the formation of alliances.",
		"beats": [
			{
				"id": "guild_formation",
				"title": "Strength in Numbers",
				"content": "Experienced crawlers form unofficial organizations. Knowledge sharing and mutual aid become crucial for survival.",
				"character_moments": ["leadership_skills", "community_building"],
				"mechanics_introduced": ["guild_mechanics", "knowledge_sharing", "group_dynamics"]
			},
			{
				"id": "betrayal_lesson",
				"title": "Trust No One",
				"content": "Not all alliances survive the pressures of the dungeon. A betrayal teaches Carl harsh lessons about human nature.",
				"character_moments": ["trust_issues", "cynicism_growth"],
				"mechanics_introduced": ["betrayal_mechanics", "trust_system"]
			}
		]
	},
	6: {
		"title": "Boss Level Reality", 
		"description": "First major boss encounter and the true scale of the challenge.",
		"beats": [
			{
				"id": "first_boss",
				"title": "David vs Goliath",
				"content": "Carl faces his first major boss. The encounter tests everything he's learned and reveals the true difficulty curve ahead.",
				"character_moments": ["facing_fear", "tactical_evolution"],
				"mechanics_introduced": ["boss_mechanics", "advanced_combat", "death_consequences"]
			}
		]
	},
	7: {
		"title": "Dungeon Politics",
		"description": "Encountering dungeon native species and their complex societies.",
		"beats": [
			{
				"id": "native_contact",
				"title": "The Old Residents",
				"content": "First meaningful contact with intelligent dungeon natives. Their perspective on the crawlers and the System provides new insights.",
				"character_moments": ["cultural_exchange", "worldview_expansion"],
				"mechanics_introduced": ["native_faction", "cultural_mechanics", "translation_system"]
			}
		]
	},
	8: {
		"title": "Water World",
		"description": "Environmental challenges and adaptation requirements.",
		"beats": [
			{
				"id": "aquatic_challenge",
				"title": "Sink or Swim",
				"content": "The first water level presents new environmental challenges. Equipment becomes crucial, and the rules change dramatically.",
				"character_moments": ["adaptation_skills", "environmental_mastery"],
				"mechanics_introduced": ["environmental_hazards", "equipment_specialization", "breath_mechanics"]
			}
		]
	},
	9: {
		"title": "The Resistance",
		"description": "Discovery of organized human resistance within the dungeon.",
		"beats": [
			{
				"id": "resistance_contact",
				"title": "The Underground",
				"content": "Carl makes contact with the human resistance. Their goals and methods force him to question his own approach to survival.",
				"character_moments": ["moral_awakening", "resistance_sympathies"],
				"mechanics_introduced": ["resistance_faction", "sabotage_mechanics", "hidden_objectives"]
			}
		]
	},
	10: {
		"title": "Mid-Point Crisis",
		"description": "Halfway point revelations and major character development.",
		"beats": [
			{
				"id": "system_truth",
				"title": "Behind the Curtain",
				"content": "Major revelations about the System's true nature and purpose. The scope of the galactic entertainment industry becomes clear.",
				"character_moments": ["existential_crisis", "purpose_realization"],
				"mechanics_introduced": ["advanced_system_knowledge", "meta_mechanics"]
			}
		]
	},
	12: {
		"title": "Moving Walls",
		"description": "Dynamic dungeon environments and increased danger.",
		"beats": [
			{
				"id": "unstable_geometry",
				"title": "Nothing Stays the Same",
				"content": "The dungeon itself becomes an enemy. Walls move, floors shift, and nowhere is truly safe anymore.",
				"character_moments": ["adaptability_peak", "paranoia_development"],
				"mechanics_introduced": ["dynamic_environment", "geometry_hazards", "temporal_mechanics"]
			}
		]
	},
	15: {
		"title": "The Halfway Mark",
		"description": "Major milestone with significant story revelations.",
		"beats": [
			{
				"id": "major_revelation",
				"title": "The True Game",
				"content": "Earth's destruction wasn't random. The deeper conspiracy behind the System's expansion across the galaxy is revealed.",
				"character_moments": ["conspiracy_realization", "larger_purpose"],
				"mechanics_introduced": ["conspiracy_mechanics", "galactic_politics"]
			}
		]
	},
	18: {
		"title": "Endgame Approaches",
		"description": "Final floor with ultimate challenges and final story beats.",
		"beats": [
			{
				"id": "final_confrontation",
				"title": "The Last Stand",
				"content": "The ultimate test. Everything Carl has learned, every relationship he's built, every choice he's made leads to this moment.",
				"character_moments": ["final_evolution", "ultimate_sacrifice"],
				"mechanics_introduced": ["endgame_mechanics", "final_boss_systems"]
			},
			{
				"id": "resolution",
				"title": "What Comes After",
				"content": "The aftermath of survival. What does victory mean when the game never truly ends?",
				"character_moments": ["victory_hollow", "future_uncertainty"],
				"mechanics_introduced": ["post_game_content", "legacy_system"]
			}
		]
	}
}

const CHARACTER_ARCS := {
	"carl": {
		"name": "Carl",
		"arc_title": "From Everyman to Legend",
		"progression": {
			1: "Confused survivor trying to understand the new reality",
			3: "Reluctant performer learning to work the system",
			6: "Tactical fighter developing real skills",
			9: "Moral center wrestling with compromise and survival",
			12: "Hardened veteran with leadership qualities",
			15: "Strategic thinker understanding the bigger picture",
			18: "Transformed hero who transcends the game itself"
		}
	}
}

const NARRATIVE_CHOICES := {
	"sponsor_moral": {
		"title": "Sponsor Ethics",
		"description": "A sponsor offers valuable equipment, but wants Carl to target other humans for entertainment",
		"floor_range": [4, 8],
		"options": [
			{
				"text": "Accept the deal - survival comes first",
				"reputation_changes": {"corporate_sponsors": 10, "human_resistance": -5, "earth_refugees": -3}
			},
			{
				"text": "Decline - maintain moral standards",
				"reputation_changes": {"corporate_sponsors": -5, "human_resistance": 8, "earth_refugees": 5}
			},
			{
				"text": "Negotiate for better terms",
				"reputation_changes": {"corporate_sponsors": 5, "crawler_guild": 3}
			}
		]
	},
	"resistance_recruitment": {
		"title": "Join the Resistance?",
		"description": "The human resistance offers membership, but it means taking real risks against the System",
		"floor_range": [9, 12],
		"options": [
			{
				"text": "Join actively - fight the system",
				"reputation_changes": {"human_resistance": 15, "ai_overlords": -10, "corporate_sponsors": -8}
			},
			{
				"text": "Provide passive support",
				"reputation_changes": {"human_resistance": 5, "ai_overlords": -3}
			},
			{
				"text": "Stay neutral - focus on survival",
				"reputation_changes": {"crawler_guild": 3}
			}
		]
	},
	"native_diplomacy": {
		"title": "Dungeon Native Relations",
		"description": "Conflict arises between crawlers and native species over territory",
		"floor_range": [7, 10],
		"options": [
			{
				"text": "Side with the crawlers - humans first",
				"reputation_changes": {"earth_refugees": 8, "dungeon_natives": -10}
			},
			{
				"text": "Negotiate peace - seek compromise",
				"reputation_changes": {"dungeon_natives": 10, "crawler_guild": 5}
			},
			{
				"text": "Stay out of it - avoid involvement",
				"reputation_changes": {}
			}
		]
	}
}

var current_floor: int = 1
var triggered_beats: Array[String] = []
var character_developments: Dictionary = {}
var narrative_choices_made: Dictionary = {}

func _ready() -> void:
	# Initialize character development tracking
	for character_id in CHARACTER_ARCS.keys():
		character_developments[character_id] = []

func advance_to_floor(floor: int) -> void:
	"""Advance story progression to a specific floor"""
	var old_floor = current_floor
	current_floor = floor
	
	# Trigger story beats for this floor
	if STORY_BEATS.has(floor):
		_trigger_floor_story_beats(floor)
	
	# Update character arcs
	_update_character_arcs(floor)
	
	# Check for narrative choices
	_check_narrative_choices(floor)
	
	print("Story progression advanced to floor %d" % floor)

func _trigger_floor_story_beats(floor: int) -> void:
	"""Trigger all story beats for a specific floor"""
	var floor_data = STORY_BEATS[floor]
	
	print("=== FLOOR %d: %s ===" % [floor, floor_data.title])
	print(floor_data.description)
	
	for beat in floor_data.beats:
		if beat.id not in triggered_beats:
			triggered_beats.append(beat.id)
			emit_signal("story_beat_triggered", beat.id, floor)
			
			# Show story beat dialog
			_show_story_beat(beat, floor)
			
			# Process character moments
			for moment in beat.get("character_moments", []):
				_process_character_moment("carl", moment)
			
			# Introduce new mechanics
			for mechanic in beat.get("mechanics_introduced", []):
				_introduce_mechanic(mechanic)

func _show_story_beat(beat: Dictionary, floor: int) -> void:
	"""Display a story beat to the player"""
	var dialog = AcceptDialog.new()
	dialog.title = "Floor %d: %s" % [floor, beat.title]
	
	# Create rich text for the content
	var rich_text = RichTextLabel.new()
	rich_text.custom_minimum_size = Vector2(600, 300)
	rich_text.text = "[font_size=14]%s[/font_size]" % beat.content
	dialog.add_child(rich_text)
	
	get_tree().current_scene.add_child(dialog)
	dialog.popup_centered()

func _update_character_arcs(floor: int) -> void:
	"""Update character development arcs based on floor progression"""
	for character_id in CHARACTER_ARCS.keys():
		var arc = CHARACTER_ARCS[character_id]
		if arc.progression.has(floor):
			var development = arc.progression[floor]
			character_developments[character_id].append({
				"floor": floor,
				"development": development
			})
			emit_signal("character_moment_unlocked", character_id, development)
			print("%s development: %s" % [arc.name, development])

func _process_character_moment(character: String, moment: String) -> void:
	"""Process a specific character development moment"""
	if not character_developments.has(character):
		character_developments[character] = []
	
	character_developments[character].append({
		"floor": current_floor,
		"moment": moment
	})
	
	emit_signal("character_moment_unlocked", character, moment)
	
	# Special processing for key moments
	match moment:
		"system_introduction":
			_introduce_system_mechanics()
		"ai_first_contact":
			_trigger_ai_interaction()
		"resistance_contact":
			_unlock_resistance_storyline()

func _introduce_mechanic(mechanic: String) -> void:
	"""Introduce new game mechanics with story context"""
	match mechanic:
		"viewer_ratings":
			print("New mechanic unlocked: Viewer ratings - Your performance is being watched and judged by galactic audiences")
		"sponsor_system":
			print("New mechanic unlocked: Sponsor system - Corporations can now offer deals and equipment")
		"resistance_faction":
			print("New mechanic unlocked: Resistance faction - Join the fight against the System")
		"environmental_hazards":
			print("New mechanic unlocked: Environmental challenges require specialized equipment and tactics")
		"dynamic_environment":
			print("New mechanic unlocked: Moving walls and shifting geometry - the dungeon itself becomes hostile")
		_:
			print("New mechanic unlocked: %s" % mechanic)

func _check_narrative_choices(floor: int) -> void:
	"""Check if any narrative choices should be presented at this floor"""
	for choice_id in NARRATIVE_CHOICES.keys():
		var choice = NARRATIVE_CHOICES[choice_id]
		var floor_range = choice.floor_range
		
		if floor >= floor_range[0] and floor <= floor_range[1]:
			if not narrative_choices_made.has(choice_id):
				_present_narrative_choice(choice_id, choice)

func _present_narrative_choice(choice_id: String, choice_data: Dictionary) -> void:
	"""Present a narrative choice to the player"""
	emit_signal("narrative_choice_presented", choice_id, choice_data.options)
	
	# Create choice dialog
	var dialog = ConfirmationDialog.new()
	dialog.title = choice_data.title
	dialog.dialog_text = choice_data.description
	
	# Add custom buttons for each option
	var vbox = VBoxContainer.new()
	dialog.add_child(vbox)
	
	for i in range(choice_data.options.size()):
		var option = choice_data.options[i]
		var button = Button.new()
		button.text = "%d. %s" % [i + 1, option.text]
		button.pressed.connect(_on_narrative_choice_selected.bind(choice_id, i))
		vbox.add_child(button)
	
	get_tree().current_scene.add_child(dialog)
	dialog.popup_centered()

func _on_narrative_choice_selected(choice_id: String, option_index: int) -> void:
	"""Handle narrative choice selection"""
	var choice_data = NARRATIVE_CHOICES[choice_id]
	var selected_option = choice_data.options[option_index]
	
	narrative_choices_made[choice_id] = {
		"option_index": option_index,
		"floor": current_floor,
		"option_data": selected_option
	}
	
	# Apply reputation changes
	var faction_system = get_node_or_null("/root/FactionSystem")
	if faction_system and selected_option.has("reputation_changes"):
		for faction_id in selected_option.reputation_changes.keys():
			var change = selected_option.reputation_changes[faction_id]
			faction_system.change_reputation(faction_id, change, "Narrative choice: %s" % choice_data.title)
	
	print("Narrative choice made: %s - Option %d" % [choice_id, option_index + 1])

func get_character_development(character_id: String) -> Array:
	"""Get character development history"""
	return character_developments.get(character_id, [])

func get_story_beat_info(beat_id: String) -> Dictionary:
	"""Get information about a specific story beat"""
	for floor in STORY_BEATS.keys():
		var floor_data = STORY_BEATS[floor]
		for beat in floor_data.beats:
			if beat.id == beat_id:
				var info = beat.duplicate()
				info["floor"] = floor
				info["floor_title"] = floor_data.title
				return info
	return {}

func is_story_beat_triggered(beat_id: String) -> bool:
	"""Check if a story beat has been triggered"""
	return beat_id in triggered_beats

func get_current_story_context() -> Dictionary:
	"""Get current story context and available information"""
	var context = {
		"current_floor": current_floor,
		"triggered_beats": triggered_beats.duplicate(),
		"character_developments": character_developments.duplicate(),
		"narrative_choices": narrative_choices_made.duplicate()
	}
	
	# Add current floor story info if available
	if STORY_BEATS.has(current_floor):
		context["current_floor_info"] = STORY_BEATS[current_floor].duplicate()
	
	return context

func _introduce_system_mechanics() -> void:
	"""Special handling for system mechanics introduction"""
	print("💻 System Interface Activated")
	print("Core survival mechanics now available: stats, inventory, and progression tracking.")

func _trigger_ai_interaction() -> void:
	"""Special handling for first AI Overlord interaction"""
	print("🤖 AI OVERLORD COMMUNICATION DETECTED")
	print("The watchers make themselves known...")

func _unlock_resistance_storyline() -> void:
	"""Special handling for resistance storyline unlock"""
	print("🔥 The Human Resistance reaches out...")
	print("New faction storylines and objectives are now available.")

func save_story_data() -> Dictionary:
	"""Save story progression state"""
	return {
		"current_floor": current_floor,
		"triggered_beats": triggered_beats,
		"character_developments": character_developments,
		"narrative_choices_made": narrative_choices_made
	}

func load_story_data(data: Dictionary) -> void:
	"""Load story progression state"""
	current_floor = data.get("current_floor", 1)
	triggered_beats = data.get("triggered_beats", [])
	character_developments = data.get("character_developments", {})
	narrative_choices_made = data.get("narrative_choices_made", {})