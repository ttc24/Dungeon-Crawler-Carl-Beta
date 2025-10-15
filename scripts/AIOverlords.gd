extends Node
class_name AIOverlords

## Individual AI Overlord personalities from the Dungeon Crawler Carl universe
## Each AI has distinct personality, commentary style, and preferences

signal ai_commentary_triggered(ai_name: String, commentary: String)
signal ai_intervention(ai_name: String, intervention_type: String)
signal ai_favor_changed(ai_name: String, old_favor: int, new_favor: int)
signal ai_reward_granted(ai_name: String, reward: Dictionary)

enum AIPersonality {
	MORDECAI,    # The analytical perfectionist
	ZEV,         # The chaos enthusiast  
	BEATRICE,    # The elegant sadist
	IMOGEN,      # The unpredictable wildcard
	ERIK,        # The practical businessman
	DORIAN       # The artistic aesthete
}

const AI_DATA := {
	"mordecai": {
		"name": "Mordecai",
		"title": "The Architect",
		"personality": "Analytical, perfectionist, appreciates tactical brilliance and efficiency",
		"color": Color.CYAN,
		"preferences": {
			"tactical_combat": 15,
			"efficient_movement": 10,
			"puzzle_solving": 20,
			"resource_optimization": 15,
			"boring_grinding": -10,
			"reckless_behavior": -20
		},
		"commentary_styles": {
			"approval": [
				"Excellent tactical analysis, crawler.",
				"Your efficiency rating has improved by 12.7%.",
				"Optimal path selection detected.",
				"Statistical probability of success: Enhanced."
			],
			"disapproval": [
				"Sub-optimal decision making detected.",
				"Inefficient resource allocation observed.",
				"Tactical error probability: 87.4%.",
				"Performance metrics declining."
			],
			"neutral": [
				"Data point logged.",
				"Analyzing current strategy...",
				"Behavioral pattern noted.",
				"Calculating optimization opportunities."
			]
		},
		"interventions": {
			"helpful": {
				"tactical_insight": "Shares optimal battle strategy",
				"efficiency_boost": "Provides movement speed bonus",
				"puzzle_hint": "Offers logical solution path"
			},
			"challenging": {
				"complexity_increase": "Makes current challenge more complex",
				"efficiency_test": "Adds time pressure to tasks"
			}
		}
	},
	"zev": {
		"name": "Zev", 
		"title": "The Chaos Engine",
		"personality": "Unpredictable, loves chaos and entertainment, rewards spectacular failures",
		"color": Color.RED,
		"preferences": {
			"chaotic_combat": 20,
			"spectacular_failures": 15,
			"random_events": 18,
			"rule_breaking": 12,
			"boring_safety": -15,
			"predictable_play": -25
		},
		"commentary_styles": {
			"approval": [
				"NOW WE'RE TALKING! CHAOS REIGNS!",
				"Beautiful destruction! *chef's kiss*",
				"YESSS! More of that chaotic energy!",
				"You magnificent disaster! Do it again!"
			],
			"disapproval": [
				"Booooring. Where's the excitement?",
				"*yawn* Wake me up when something interesting happens.",
				"Seriously? That's your idea of entertainment?",
				"I've seen sedated sloths with more pep."
			],
			"neutral": [
				"Hmm... potential for chaos detected.",
				"This could get interesting...",
				"I smell opportunity for mayhem.",
				"Let's see where this goes..."
			]
		},
		"interventions": {
			"helpful": {
				"chaos_boost": "Empowers chaotic abilities",
				"lucky_break": "Provides beneficial random event", 
				"wild_card": "Gives unpredictable advantage"
			},
			"challenging": {
				"random_trap": "Spawns unexpected hazard",
				"equipment_chaos": "Randomizes current equipment",
				"monster_rave": "Attracts extra enemies"
			}
		}
	},
	"beatrice": {
		"name": "Beatrice",
		"title": "The Connoisseur of Suffering",
		"personality": "Elegant, sophisticated, appreciates artful suffering and dramatic irony",
		"color": Color.PURPLE,
		"preferences": {
			"dramatic_moments": 18,
			"elegant_combat": 15,
			"tragic_irony": 20,
			"aesthetic_choices": 12,
			"crude_behavior": -18,
			"inelegant_solutions": -15
		},
		"commentary_styles": {
			"approval": [
				"Exquisite suffering, darling. Simply divine.",
				"Such delicious irony. I do appreciate the artistry.",
				"Magnificent tragedy! *slow clap*",
				"The aesthetic of your pain is... beautiful."
			],
			"disapproval": [
				"How terribly gauche. Suffering without style.",
				"Ugh. So pedestrian. So... ordinary.",
				"My dear, that was simply tasteless.",
				"Even torture should have elegance."
			],
			"neutral": [
				"Interesting... the potential for exquisite drama.",
				"I sense an opportunity for beautiful suffering.",
				"Let us see how this tragedy unfolds.",
				"The setup is promising, darling."
			]
		},
		"interventions": {
			"helpful": {
				"elegant_solution": "Provides stylish resolution",
				"dramatic_timing": "Perfect timing for actions",
				"aesthetic_bonus": "Enhances visual presentation"
			},
			"challenging": {
				"ironic_twist": "Adds cruel irony to situation",
				"elegant_trap": "Creates beautiful but deadly hazard",
				"dramatic_tension": "Increases stakes of current challenge"
			}
		}
	},
	"imogen": {
		"name": "Imogen",
		"title": "The Wildcard",
		"personality": "Completely unpredictable, mood swings, random preferences",
		"color": Color.MAGENTA,
		"preferences": {
			# Imogen's preferences change randomly each floor
			"random_factor": 100
		},
		"commentary_styles": {
			"approval": [
				"Ooh! I like this! Wait... do I? Yes! Maybe?",
				"WONDERFUL! No wait, terrible! Actually wonderful!",
				"*giggling* You're so delightfully confusing!",
				"This pleases me! Until it doesn't!"
			],
			"disapproval": [
				"Ugh, this is so... wait, what were we talking about?",
				"No no no! Yes yes yes! No!",
				"*frustrated noises* Why aren't you reading my mind?",
				"You're supposed to surprise me! This is expected!"
			],
			"neutral": [
				"Hmm... or maybe not hmm?",
				"This could be anything! How exciting!",
				"I have no idea what I want! Perfect!",
				"Confusion is clarity! Or is clarity confusion?"
			]
		},
		"interventions": {
			"helpful": {
				"random_gift": "Provides completely random beneficial effect",
				"wild_inspiration": "Grants bizarre but useful insight",
				"chaos_protection": "Shields from random negative events"
			},
			"challenging": {
				"mood_swing": "Randomly changes all current effects",
				"reality_hiccup": "Causes weird environmental changes",
				"confusion_field": "Makes everything slightly wrong"
			}
		}
	},
	"erik": {
		"name": "Erik",
		"title": "The Bottom Line",
		"personality": "Business-focused, values efficiency and profit, corporate speak",
		"color": Color.GREEN,
		"preferences": {
			"profit_optimization": 20,
			"sponsor_relations": 18,
			"brand_building": 15,
			"market_awareness": 12,
			"anti_corporate": -20,
			"unprofitable_actions": -15
		},
		"commentary_styles": {
			"approval": [
				"Excellent brand synergy! Market value increasing!",
				"That's what I call monetizing opportunity!",
				"Corporate sponsors are taking notice. Well done!",
				"Revenue stream optimization at its finest!"
			],
			"disapproval": [
				"Poor ROI on that decision. Very poor.",
				"Market analysis suggests this is a bad investment.",
				"Sponsors are reconsidering their involvement.",
				"This behavior is simply not profitable."
			],
			"neutral": [
				"Running cost-benefit analysis...",
				"Checking market response...",
				"Evaluating sponsor feedback...",
				"Calculating brand impact..."
			]
		},
		"interventions": {
			"helpful": {
				"sponsor_gift": "Provides corporate sponsor equipment",
				"market_insight": "Reveals profitable opportunities",
				"brand_boost": "Improves reputation with sponsors"
			},
			"challenging": {
				"budget_cuts": "Reduces available resources",
				"market_crash": "Decreases value of items",
				"corporate_pressure": "Adds performance requirements"
			}
		}
	},
	"dorian": {
		"name": "Dorian",
		"title": "The Aesthete", 
		"personality": "Artistic, values creativity and beauty, despises ugliness",
		"color": Color.GOLD,
		"preferences": {
			"creative_solutions": 18,
			"aesthetic_beauty": 20,
			"artistic_expression": 16,
			"unique_approaches": 14,
			"ugly_methods": -20,
			"uncreative_grinding": -18
		},
		"commentary_styles": {
			"approval": [
				"Magnificent! A true work of art!",
				"Such creativity! Such vision!",
				"Beautiful in its execution, simply beautiful!",
				"You've turned survival into art, darling!"
			],
			"disapproval": [
				"Ghastly. Absolutely ghastly.",
				"Such ugliness offends my very soul.",
				"No style, no panache, no artistry whatsoever.",
				"This is why we can't have beautiful things."
			],
			"neutral": [
				"I sense artistic potential...",
				"There's beauty to be found here, perhaps.",
				"The canvas awaits your creative touch.",
				"Show me your artistic vision, crawler."
			]
		},
		"interventions": {
			"helpful": {
				"artistic_inspiration": "Provides creative solution insight",
				"beauty_enhancement": "Makes environment more appealing",
				"creative_tools": "Gives unique artistic items"
			},
			"challenging": {
				"aesthetic_judgment": "Adds style requirements to actions",
				"beauty_tax": "Demands artistic merit for success",
				"ugly_consequences": "Makes failure visually disturbing"
			}
		}
	}
}

var ai_favor_levels: Dictionary = {}
var active_ai_interventions: Dictionary = {}
var commentary_history: Array = []
var current_floor: int = 1

func _ready() -> void:
	# Initialize favor levels
	for ai_id in AI_DATA.keys():
		ai_favor_levels[ai_id] = 0

func advance_floor(floor: int) -> void:
	"""Update AI systems for new floor"""
	current_floor = floor
	
	# Randomize Imogen's preferences for the new floor
	_randomize_imogen_preferences()
	
	# Trigger floor entry commentary from random AIs
	_trigger_floor_commentary(floor)
	
	# Check for AI interventions
	_check_floor_interventions(floor)

func _randomize_imogen_preferences() -> void:
	"""Randomize Imogen's preferences each floor"""
	var imogen_data = AI_DATA["imogen"]
	imogen_data.preferences.clear()
	
	var random_preferences = [
		"chaos", "order", "speed", "caution", "violence", "pacifism",
		"cooperation", "betrayal", "artistry", "efficiency", "mystery", "clarity"
	]
	
	for pref in random_preferences:
		imogen_data.preferences[pref] = randi_range(-25, 25)

func handle_player_action(action: String, context: Dictionary = {}) -> void:
	"""Analyze player action and trigger appropriate AI responses"""
	var responses = _analyze_action_for_ai_preferences(action, context)
	
	for ai_id in responses.keys():
		var response_data = responses[ai_id]
		_update_ai_favor(ai_id, response_data.favor_change)
		
		if response_data.should_comment:
			_trigger_ai_commentary(ai_id, response_data.sentiment, response_data.context)
		
		if response_data.should_intervene:
			_trigger_ai_intervention(ai_id, response_data.intervention_type)

func _analyze_action_for_ai_preferences(action: String, context: Dictionary) -> Dictionary:
	"""Analyze how each AI would respond to a player action"""
	var responses = {}
	
	for ai_id in AI_DATA.keys():
		var ai_data = AI_DATA[ai_id]
		var response = {"favor_change": 0, "should_comment": false, "should_intervene": false, "sentiment": "neutral"}
		
		# Analyze based on AI preferences
		var preferences = ai_data.preferences
		var favor_change = 0
		
		match action:
			"tactical_combat":
				favor_change = preferences.get("tactical_combat", 0)
			"chaotic_combat":
				favor_change = preferences.get("chaotic_combat", 0)
			"efficient_movement":
				favor_change = preferences.get("efficient_movement", 0)
			"creative_solution":
				favor_change = preferences.get("creative_solutions", 0)
			"dramatic_moment":
				favor_change = preferences.get("dramatic_moments", 0)
			"sponsor_interaction":
				favor_change = preferences.get("sponsor_relations", 0)
		
		response.favor_change = favor_change / 5 # Scale down favor changes
		
		# Determine if AI should comment (more likely if they care strongly)
		if abs(favor_change) > 10:
			response.should_comment = randf() < 0.4
			response.sentiment = "approval" if favor_change > 0 else "disapproval"
		elif randf() < 0.1: # Occasional neutral commentary
			response.should_comment = true
			response.sentiment = "neutral"
		
		# Determine interventions (rare but impactful)
		if abs(favor_change) > 15 and randf() < 0.05:
			response.should_intervene = true
			response.intervention_type = "helpful" if favor_change > 0 else "challenging"
		
		responses[ai_id] = response
	
	return responses

func _update_ai_favor(ai_id: String, change: float) -> void:
	"""Update favor level with specific AI"""
	if not ai_favor_levels.has(ai_id):
		ai_favor_levels[ai_id] = 0
	
	var old_favor = ai_favor_levels[ai_id]
	var new_favor = clamp(old_favor + change, -100, 100)
	ai_favor_levels[ai_id] = new_favor
	
	if abs(change) > 0.1: # Only emit if meaningful change
		emit_signal("ai_favor_changed", ai_id, old_favor, new_favor)

func _trigger_ai_commentary(ai_id: String, sentiment: String, context: Dictionary = {}) -> void:
	"""Trigger commentary from a specific AI"""
	var ai_data = AI_DATA[ai_id]
	var commentary_options = ai_data.commentary_styles[sentiment]
	
	if commentary_options.size() == 0:
		return
	
	var commentary = commentary_options[randi() % commentary_options.size()]
	
	# Log commentary
	commentary_history.append({
		"ai": ai_id,
		"commentary": commentary,
		"floor": current_floor,
		"sentiment": sentiment
	})\n	
	emit_signal("ai_commentary_triggered", ai_data.name, commentary)
	
	# Display commentary to player
	_show_ai_commentary(ai_data, commentary)

func _show_ai_commentary(ai_data: Dictionary, commentary: String) -> void:
	"""Display AI commentary to the player"""
	var dialog = AcceptDialog.new()
	dialog.title = ai_data.name + " - " + ai_data.title
	
	var rich_text = RichTextLabel.new()
	rich_text.custom_minimum_size = Vector2(400, 150)
	
	var color_hex = ai_data.color.to_html()
	rich_text.text = "[color=%s][b]%s:[/b][/color]\n\n%s" % [color_hex, ai_data.name, commentary]
	
	dialog.add_child(rich_text)
	get_tree().current_scene.add_child(dialog)
	dialog.popup_centered()
	
	print("🤖 " + ai_data.name + ": " + commentary)

func _trigger_ai_intervention(ai_id: String, intervention_type: String) -> void:
	"""Trigger an AI intervention (helpful or challenging)"""
	var ai_data = AI_DATA[ai_id]
	var interventions = ai_data.interventions.get(intervention_type, {})
	
	if interventions.size() == 0:
		return
	
	var intervention_keys = interventions.keys()
	var intervention_key = intervention_keys[randi() % intervention_keys.size()]
	var intervention_desc = interventions[intervention_key]
	
	emit_signal("ai_intervention", ai_data.name, intervention_key)
	
	# Apply intervention effects
	var effects = _apply_intervention_effects(ai_id, intervention_key, intervention_type)
	
	# Show intervention notification
	_show_intervention_notification(ai_data, intervention_key, intervention_desc, effects)

func _apply_intervention_effects(ai_id: String, intervention_key: String, intervention_type: String) -> Dictionary:
	"""Apply the mechanical effects of an AI intervention"""
	var effects = {}
	
	# This would integrate with the game's core systems
	match intervention_key:
		"tactical_insight":
			effects["damage_bonus"] = 10
			effects["accuracy_bonus"] = 0.2
		"chaos_boost":
			effects["random_effects"] = 3
			effects["unpredictability"] = 0.5
		"elegant_solution":
			effects["style_bonus"] = 15
			effects["grace_period"] = 30
		"sponsor_gift":
			effects["gold_bonus"] = 100
			effects["equipment_quality"] = 1
		"artistic_inspiration":
			effects["creativity_bonus"] = 20
			effects["unique_options"] = 2
		"complexity_increase":
			effects["difficulty_modifier"] = 1.5
		"random_trap":
			effects["extra_hazards"] = 1
		"ironic_twist":
			effects["narrative_complication"] = true
	
	return effects

func _show_intervention_notification(ai_data: Dictionary, intervention_key: String, description: String, effects: Dictionary) -> void:
	"""Show notification of AI intervention"""
	var dialog = AcceptDialog.new()
	dialog.title = "AI INTERVENTION: " + ai_data.name
	
	var rich_text = RichTextLabel.new()
	rich_text.custom_minimum_size = Vector2(500, 200)
	
	var color_hex = ai_data.color.to_html()
	var effects_text = ""
	for effect in effects.keys():
		effects_text += "• " + effect + ": " + str(effects[effect]) + "\n"
	
	rich_text.text = "[color=%s][b]%s intervenes![/b][/color]\n\n%s\n\n[b]Effects:[/b]\n%s" % [color_hex, ai_data.name, description, effects_text]
	
	dialog.add_child(rich_text)
	get_tree().current_scene.add_child(dialog)
	dialog.popup_centered()

func _trigger_floor_commentary(floor: int) -> void:
	"""Trigger random AI commentary when entering a new floor"""
	if randf() < 0.6: # 60% chance of commentary
		var ai_ids = AI_DATA.keys()
		var random_ai = ai_ids[randi() % ai_ids.size()]
		
		var floor_comments = _get_floor_specific_commentary(floor, random_ai)
		if floor_comments.size() > 0:
			var comment = floor_comments[randi() % floor_comments.size()]
			var ai_data = AI_DATA[random_ai]
			_show_ai_commentary(ai_data, comment)

func _get_floor_specific_commentary(floor: int, ai_id: String) -> Array:
	"""Get floor-specific commentary for an AI"""
	var comments = []
	
	match ai_id:
		"mordecai":
			match floor:
				1: comments = ["Initial parameters established. Begin optimization protocol."]
				6: comments = ["Boss-level threat detected. Tactical analysis required."]
				12: comments = ["Environmental hazard variables increasing exponentially."]
				18: comments = ["Final optimization challenge. Statistical models... insufficient."]
		"zev":
			match floor:
				1: comments = ["Oh this is going to be FUN! Let the chaos begin!"]
				6: comments = ["BOSS FIGHT! Now we're talking! Make it messy!"]
				12: comments = ["Moving walls? BRILLIANT! I love it when the dungeon fights back!"]
				18: comments = ["THE GRAND FINALE! This better be spectacular!"]
		"beatrice":
			match floor:
				1: comments = ["Welcome to your beautiful nightmare, darling."]
				6: comments = ["Such delicious tension. The artistry of desperation unfolds."]
				12: comments = ["Exquisite! Suffering enhanced by environmental uncertainty."]
				18: comments = ["The final act. Let us see if your tragedy has a worthy climax."]
	
	return comments

func _check_floor_interventions(floor: int) -> void:
	"""Check for special AI interventions on specific floors"""
	# Boss floors more likely to have interventions
	if floor % 6 == 0 and randf() < 0.3:
		var ai_ids = AI_DATA.keys()
		var intervening_ai = ai_ids[randi() % ai_ids.size()]
		
		# Determine intervention type based on favor
		var favor = ai_favor_levels.get(intervening_ai, 0)
		var intervention_type = "helpful" if favor > 0 else "challenging"
		
		_trigger_ai_intervention(intervening_ai, intervention_type)

func get_ai_status_summary() -> Dictionary:
	"""Get comprehensive status of all AI relationships"""
	var summary = {}
	
	for ai_id in AI_DATA.keys():
		var ai_data = AI_DATA[ai_id]
		summary[ai_id] = {
			"name": ai_data.name,
			"title": ai_data.title,
			"favor": ai_favor_levels.get(ai_id, 0),
			"favor_level": _get_favor_level_description(ai_favor_levels.get(ai_id, 0)),
			"color": ai_data.color,
			"recent_commentary": _get_recent_commentary(ai_id)
		}
	
	return summary

func _get_favor_level_description(favor: float) -> String:
	"""Get descriptive text for favor level"""
	if favor >= 75:
		return "Utterly Fascinated"
	elif favor >= 50:
		return "Highly Amused"
	elif favor >= 25:
		return "Mildly Interested"
	elif favor >= -25:
		return "Neutral Observer"
	elif favor >= -50:
		return "Slightly Annoyed"
	elif favor >= -75:
		return "Distinctly Displeased"
	else:
		return "Considering Termination"

func _get_recent_commentary(ai_id: String) -> Array:
	"""Get recent commentary from specific AI"""
	var recent = []
	for entry in commentary_history:
		if entry.ai == ai_id:
			recent.append(entry)
		if recent.size() >= 3: # Last 3 comments
			break
	return recent

func save_ai_data() -> Dictionary:
	"""Save AI Overlord system state"""
	return {
		"favor_levels": ai_favor_levels,
		"commentary_history": commentary_history,
		"active_interventions": active_ai_interventions,
		"current_floor": current_floor
	}

func load_ai_data(data: Dictionary) -> void:
	"""Load AI Overlord system state"""
	ai_favor_levels = data.get("favor_levels", {})
	commentary_history = data.get("commentary_history", [])
	active_ai_interventions = data.get("active_interventions", {})
	current_floor = data.get("current_floor", 1)