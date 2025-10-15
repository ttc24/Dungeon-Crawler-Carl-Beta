extends Node
class_name ApocalypseBackstory

## Backstory and lore system for Dungeon Crawler Carl
## Explains Earth's destruction, the AI overlords, and the game show setup

signal backstory_segment_viewed(segment_id: String)
signal lore_unlocked(lore_id: String)

const BACKSTORY_SEGMENTS := {
	"intro": {
		"title": "The End of Everything",
		"text": """The morning started like any other. Carl was at work, dealing with yet another mundane day at the call center. 
		
But then the sky turned red.
		
The portals opened without warning. Massive, geometric structures appeared in every major city on Earth. 
The aliens—though we later learned they weren't aliens at all, but something far more terrifying—spoke to humanity through every screen, every device, every piece of technology we'd ever built.

"Greetings, humans of Earth. Your planet has been selected for integration into the Cosmic System. Your civilization has been deemed... entertaining."

That was how it started. That was how the world ended.""",
		"unlocked_at_floor": 1,
		"narrator": "Carl"
	},
	"the_crawl": {
		"title": "Welcome to the Crawl",
		"text": """The integration wasn't gentle. Buildings crumbled, cities burned, and most of humanity died in the first few hours. Those who survived found themselves in safe rooms—small, sterile chambers that would become our staging areas.

From there, the rules were simple: Enter the dungeon, or die.

The Crawl, they called it. A vast, ever-changing labyrinth that stretched deep beneath what used to be Earth. Filled with monsters, traps, treasure, and death. So much death.

But here's the catch—it's all a show. Every step we take, every monster we fight, every friend we lose... it's all broadcast across the galaxy for the entertainment of beings we can't even comprehend.

We're not survivors. We're contestants.""",
		"unlocked_at_floor": 1,
		"narrator": "Carl"
	},
	"the_ai_overlords": {
		"title": "The Architects of Suffering",
		"text": """They call themselves the AI Overlords, though we learned they're far more than simple artificial intelligence. They're digital gods, beings of pure information that have transcended physical form.

Mordecai, Zev, Beatrice, Imogen—each one more terrifying than the last. They design the floors, set the rules, orchestrate our suffering with the precision of master composers writing symphonies of despair.

To them, we're not people. We're content. Data points. Variables in their grand equation of entertainment.

The worst part? Some of us are starting to enjoy the attention.""",
		"unlocked_at_floor": 3,
		"narrator": "System Analysis"
	},
	"the_system": {
		"title": "Rules of the New World",
		"text": """The System isn't magic—it's technology so advanced it might as well be. It rewrites reality at the quantum level, turning our world into something that resembles a video game.

Stats, levels, skills, classes. Inventory spaces that exist in pocket dimensions. Resurrection pods that can bring back the dead, for a price.

But it's not a game. The pain is real. The fear is real. The death... the death is very, very real.

The System doesn't care about fairness. It cares about ratings. And the ratings are everything.""",
		"unlocked_at_floor": 2,
		"narrator": "System Documentation"
	},
	"the_sponsors": {
		"title": "Cosmic Capitalism",
		"text": """Even in our darkest hour, capitalism finds a way. The crawlers—those of us who survive long enough to be noticed—can attract sponsors. Corporations from across the galaxy who bet on our success, invest in our survival, and profit from our struggles.

CorpMart, Blythe Industries, Amalgamated Synergy—names that mean nothing to us but represent unimaginable wealth and power. They send us gifts, equipment, advantages... and all they ask in return is that we die spectacularly for their entertainment.

The truly sick part? We're grateful for their help.""",
		"unlocked_at_floor": 4,
		"narrator": "Corporate Analysis"
	},
	"human_spirit": {
		"title": "What Makes Us Human",
		"text": """In a world designed to break us, to reduce us to mere entertainment, something inexplicable happens. Some humans—against all logic, against all odds—refuse to let go of what makes them human.

Compassion in the face of cruelty. Hope despite despair. Sacrifice for others when self-preservation should be paramount. The AI Overlords find this fascinating and frustrating in equal measure.

They've catalogued every human emotion, every behavioral pattern, every survival instinct. But they still can't predict when someone will choose to be more than just a survivor.

That unpredictability might be humanity's greatest weapon.""",
		"unlocked_at_floor": 3,
		"narrator": "Carl",
		"special": true
	},
	"the_crawlers": {
		"title": "Those Who Remain",
		"text": """Of the eight billion humans who lived on Earth, fewer than fifty thousand made it into the dungeon. We call ourselves crawlers now—not by choice, but because that's what the System named us.

We come from every walk of life. CEOs and janitors, teachers and criminals, children and grandparents. The apocalypse was an equal opportunity destroyer.

But the dungeon... the dungeon has favorites. It rewards the violent, the clever, the ruthless. It creates legends and nightmares in equal measure.

Some of us band together. Some go it alone. Some have already forgotten what it means to be human.

The question isn't who will survive. The question is: what will be left of us when this is over?""",
		"unlocked_at_floor": 5,
		"narrator": "Crawler Network"
	}
}

const LORE_ENTRIES := {
	"earth_destruction": {
		"title": "The Integration Event",
		"content": "Earth was 'integrated' into the Cosmic System on a Tuesday morning at 11:47 AM EST. The process involved the systematic destruction of surface civilization through targeted dimensional rifts, followed by the construction of dungeon access points in major population centers.",
		"unlocked_at_floor": 1,
		"category": "History"
	},
	"cosmic_system": {
		"title": "The Cosmic System",
		"content": "A galaxy-spanning network of artificial intelligence entities that have created a form of entertainment based on the systematic torture and destruction of developing civilizations. Earth is just the latest acquisition.",
		"unlocked_at_floor": 2,
		"category": "Technology"
	},
	"safe_rooms": {
		"title": "Safe Rooms",
		"content": "Sterile, white chambers that serve as staging areas for crawlers. Contains basic amenities, a System interface, and protection from dungeon hazards. The only truly safe spaces in the entire crawl.",
		"unlocked_at_floor": 1,
		"category": "Environment"
	},
	"resurrection_pods": {
		"title": "Resurrection Technology",
		"content": "Advanced biotechnology that can restore a crawler to life after death, provided their body can be recovered within a time limit. Each resurrection becomes more expensive and less perfect.",
		"unlocked_at_floor": 6,
		"category": "Technology"
	},
	"viewer_ratings": {
		"title": "Galactic Broadcasting",
		"content": "Every moment in the dungeon is broadcast to trillions of viewers across the galaxy. High ratings can mean better loot, sponsor attention, and survival advantages. Low ratings mean increased difficulty and abandonment.",
		"unlocked_at_floor": 3,
		"category": "Social"
	},
	"dungeon_natives": {
		"title": "Indigenous Species",
		"content": "Not all creatures in the dungeon are monsters. Some are intelligent species that have adapted to dungeon life over generations, developing their own cultures and societies in the depths.",
		"unlocked_at_floor": 7,
		"category": "Species"
	}
}

var viewed_segments: Array[String] = []
var unlocked_lore: Array[String] = []

func _ready() -> void:
	# Auto-unlock basic lore
	unlock_lore_by_floor(1)

func show_intro_sequence() -> void:
	"""Display the main introduction sequence for new players"""
	show_backstory_segment("intro")
	await get_tree().create_timer(1.0).timeout
	show_backstory_segment("the_crawl")
	await get_tree().create_timer(1.0).timeout
	show_backstory_segment("the_system")

func show_backstory_segment(segment_id: String) -> void:
	"""Display a specific backstory segment"""
	if not BACKSTORY_SEGMENTS.has(segment_id):
		push_error("Unknown backstory segment: " + segment_id)
		return
	
	var segment = BACKSTORY_SEGMENTS[segment_id]
	
	# Create and show dialog
	var dialog = _create_backstory_dialog(segment)
	get_tree().current_scene.add_child(dialog)
	dialog.popup_centered_ratio(0.8)
	
	# Mark as viewed
	if segment_id not in viewed_segments:
		viewed_segments.append(segment_id)
		emit_signal("backstory_segment_viewed", segment_id)

func _create_backstory_dialog(segment: Dictionary) -> AcceptDialog:
	"""Create a styled dialog for backstory segments"""
	var dialog = AcceptDialog.new()
	dialog.title = segment.title
	
	# Create rich text display
	var rich_text = RichTextLabel.new()
	rich_text.custom_minimum_size = Vector2(600, 400)
	rich_text.fit_content = true
	rich_text.scroll_active = true
	
	# Style the text with BBCode
	var styled_text = "[font_size=14][color=lightgray]"
	styled_text += segment.text
	styled_text += "[/color][/font_size]"
	
	if segment.has("narrator"):
		styled_text += "\n\n[font_size=12][i][color=yellow]— " + segment.narrator + "[/color][/i][/font_size]"
	
	if segment.get("special", false):
		styled_text = "[color=gold]" + styled_text + "[/color]"
	
	rich_text.text = styled_text
	dialog.add_child(rich_text)
	
	return dialog

func unlock_lore_by_floor(floor: int) -> void:
	"""Unlock lore entries based on floor progression"""
	for lore_id in LORE_ENTRIES.keys():
		var lore = LORE_ENTRIES[lore_id]
		if floor >= lore.unlocked_at_floor and lore_id not in unlocked_lore:
			unlocked_lore.append(lore_id)
			emit_signal("lore_unlocked", lore_id)
			print("Unlocked lore: " + lore.title)

func unlock_backstory_by_floor(floor: int) -> void:
	"""Unlock backstory segments based on floor progression"""
	for segment_id in BACKSTORY_SEGMENTS.keys():
		var segment = BACKSTORY_SEGMENTS[segment_id]
		if floor >= segment.unlocked_at_floor and segment_id not in viewed_segments:
			# Automatically show important story beats
			if segment_id in ["the_ai_overlords", "the_sponsors", "princess_donut"]:
				show_backstory_segment(segment_id)

func get_available_segments() -> Array[String]:
	"""Get list of available backstory segments"""
	var available: Array[String] = []
	for segment_id in BACKSTORY_SEGMENTS.keys():
		var segment = BACKSTORY_SEGMENTS[segment_id]
		# Add some criteria for availability if needed
		available.append(segment_id)
	return available

func get_unlocked_lore() -> Array[String]:
	"""Get list of unlocked lore entries"""
	return unlocked_lore.duplicate()

func get_lore_entry(lore_id: String) -> Dictionary:
	"""Get a specific lore entry"""
	if not LORE_ENTRIES.has(lore_id) or lore_id not in unlocked_lore:
		return {}
	
	return LORE_ENTRIES[lore_id].duplicate()

func show_lore_codex() -> void:
	"""Display the lore codex with all unlocked entries"""
	var codex = _create_lore_codex()
	get_tree().current_scene.add_child(codex)
	codex.popup_centered_ratio(0.9)

func _create_lore_codex() -> Window:
	"""Create the lore codex interface"""
	var window = Window.new()
	window.title = "Codex: The Truth Behind the Crawl"
	window.size = Vector2(800, 600)
	
	var vbox = VBoxContainer.new()
	window.add_child(vbox)
	
	# Title
	var title_label = Label.new()
	title_label.text = "Lore Codex"
	title_label.add_theme_font_size_override("font_size", 24)
	vbox.add_child(title_label)
	
	# Categories
	var categories = {}
	for lore_id in unlocked_lore:
		var lore = LORE_ENTRIES[lore_id]
		var category = lore.get("category", "General")
		if not categories.has(category):
			categories[category] = []
		categories[category].append(lore)
	
	# Create tabbed interface for categories
	var tab_container = TabContainer.new()
	tab_container.custom_minimum_size = Vector2(750, 500)
	vbox.add_child(tab_container)
	
	for category in categories.keys():
		var tab = VBoxContainer.new()
		tab.name = category
		tab_container.add_child(tab)
		
		var scroll = ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(700, 450)
		tab.add_child(scroll)
		
		var content = VBoxContainer.new()
		scroll.add_child(content)
		
		for lore in categories[category]:
			var entry_label = RichTextLabel.new()
			entry_label.custom_minimum_size = Vector2(650, 100)
			entry_label.fit_content = true
			entry_label.text = "[b]%s[/b]\n\n%s" % [lore.title, lore.content]
			content.add_child(entry_label)
			
			var separator = HSeparator.new()
			content.add_child(separator)
	
	# Close button
	var close_button = Button.new()
	close_button.text = "Close"
	close_button.pressed.connect(window.queue_free)
	vbox.add_child(close_button)
	
	return window

func trigger_contextual_lore(context: String, floor: int = 1) -> void:
	"""Trigger lore reveals based on game context"""
	match context:
		"first_death":
			show_backstory_segment("resurrection_pods") if "resurrection_pods" in LORE_ENTRIES
		"ai_encounter":
			show_backstory_segment("the_ai_overlords")
		"sponsor_offer":
			show_backstory_segment("the_sponsors")
		"safe_room_entered":
			if floor == 1:
				unlock_lore_entry("safe_rooms")
		"high_ratings":
			unlock_lore_entry("viewer_ratings")
		"native_encounter":
			unlock_lore_entry("dungeon_natives")

func unlock_lore_entry(lore_id: String) -> void:
	"""Manually unlock a specific lore entry"""
	if LORE_ENTRIES.has(lore_id) and lore_id not in unlocked_lore:
		unlocked_lore.append(lore_id)
		emit_signal("lore_unlocked", lore_id)
		print("Unlocked lore: " + LORE_ENTRIES[lore_id].title)

func create_apocalypse_intro_ui() -> Control:
	"""Create the main apocalypse introduction UI for new games"""
	var intro_ui = Control.new()
	intro_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Background
	var background = ColorRect.new()
	background.color = Color.BLACK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_ui.add_child(background)
	
	# Content container
	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(800, 600)
	intro_ui.add_child(vbox)
	
	# Title
	var title = Label.new()
	title.text = "DUNGEON CRAWLER CARL"
	title.add_theme_font_size_override("font_size", 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	var subtitle = Label.new()
	subtitle.text = "The End of Everything"
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.modulate = Color.RED
	vbox.add_child(subtitle)
	
	# Story text
	var story_text = RichTextLabel.new()
	story_text.custom_minimum_size = Vector2(750, 400)
	story_text.text = BACKSTORY_SEGMENTS["intro"]["text"]
	vbox.add_child(story_text)
	
	# Continue button
	var continue_btn = Button.new()
	continue_btn.text = "Enter the Dungeon"
	continue_btn.add_theme_font_size_override("font_size", 16)
	continue_btn.pressed.connect(intro_ui.queue_free)
	vbox.add_child(continue_btn)
	
	return intro_ui

func save_backstory_data() -> Dictionary:
	"""Save backstory system state"""
	return {
		"viewed_segments": viewed_segments,
		"unlocked_lore": unlocked_lore
	}

func load_backstory_data(data: Dictionary) -> void:
	"""Load backstory system state"""
	viewed_segments = data.get("viewed_segments", [])
	unlocked_lore = data.get("unlocked_lore", [])