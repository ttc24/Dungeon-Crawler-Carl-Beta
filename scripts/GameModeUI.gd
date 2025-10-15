extends Control
class_name GameModeUI

## UI for selecting game modes, difficulties, and New Game Plus

signal mode_selected(game_mode: String, difficulty: String, is_new_game_plus: bool)
signal ui_closed()

@onready var mode_container := $VBoxContainer
@onready var difficulty_panel := $DifficultyPanel
@onready var special_modes_panel := $SpecialModesPanel
@onready var new_game_plus_panel := $NewGamePlusPanel
@onready var confirmation_dialog := $ConfirmationDialog

var game_modes: GameModes
var selected_difficulty := "normal"
var selected_game_mode := "normal"
var is_new_game_plus := false

func _ready() -> void:
	game_modes = GameModes.new()
	setup_ui()
	refresh_ui()

func setup_ui() -> void:
	# Main container
	var main_vbox := VBoxContainer.new()
	add_child(main_vbox)
	
	# Title
	var title := Label.new()
	title.text = "Select Game Mode"
	title.add_theme_stylebox_override("normal", _create_title_style())
	main_vbox.add_child(title)
	
	# Mode selection tabs
	var tab_container := TabContainer.new()
	tab_container.custom_minimum_size = Vector2(800, 600)
	main_vbox.add_child(tab_container)
	
	# Difficulty tab
	difficulty_panel = _create_difficulty_panel()
	difficulty_panel.name = "Difficulty"
	tab_container.add_child(difficulty_panel)
	
	# Special Modes tab
	special_modes_panel = _create_special_modes_panel()
	special_modes_panel.name = "Special Modes"
	tab_container.add_child(special_modes_panel)
	
	# New Game Plus tab
	new_game_plus_panel = _create_new_game_plus_panel()
	new_game_plus_panel.name = "New Game+"
	tab_container.add_child(new_game_plus_panel)
	
	# Buttons
	var button_hbox := HBoxContainer.new()
	main_vbox.add_child(button_hbox)
	
	var start_button := Button.new()
	start_button.text = "Start Game"
	start_button.pressed.connect(_on_start_pressed)
	button_hbox.add_child(start_button)
	
	var cancel_button := Button.new()
	cancel_button.text = "Cancel"
	cancel_button.pressed.connect(_on_cancel_pressed)
	button_hbox.add_child(cancel_button)
	
	# Confirmation dialog
	confirmation_dialog = ConfirmationDialog.new()
	confirmation_dialog.dialog_text = "Are you sure you want to start this game mode?"
	confirmation_dialog.confirmed.connect(_on_confirmed)
	add_child(confirmation_dialog)

func _create_difficulty_panel() -> Control:
	var panel := ScrollContainer.new()
	var vbox := VBoxContainer.new()
	panel.add_child(vbox)
	
	var info_label := RichTextLabel.new()
	info_label.text = "[center]Choose your difficulty level[/center]\n"
	info_label.text += "Difficulty affects enemy strength, loot rates, and scoring multipliers."
	info_label.custom_minimum_size.y = 80
	info_label.fit_content = true
	vbox.add_child(info_label)
	
	var difficulty_group := ButtonGroup.new()
	
	for difficulty_data in game_modes.get_available_difficulties():
		var difficulty_option := _create_difficulty_option(difficulty_data, difficulty_group)
		vbox.add_child(difficulty_option)
	
	return panel

func _create_difficulty_option(difficulty_data: Dictionary, group: ButtonGroup) -> Control:
	var container := VBoxContainer.new()
	container.add_theme_constant_override("separation", 8)
	
	var radio := CheckBox.new()
	radio.text = difficulty_data["name"]
	radio.button_group = group
	radio.toggled.connect(_on_difficulty_selected.bind(difficulty_data["id"]))
	
	if difficulty_data["id"] == "normal":
		radio.button_pressed = true
	
	container.add_child(radio)
	
	var desc_label := RichTextLabel.new()
	desc_label.text = "[color=gray]" + difficulty_data["description"] + "[/color]"
	desc_label.custom_minimum_size.y = 40
	desc_label.fit_content = true
	container.add_child(desc_label)
	
	# Show modifiers
	var modifiers := difficulty_data["modifiers"]
	var modifier_text := "[font_size=12]"
	
	if modifiers.get("enemy_hp_mult", 1.0) != 1.0:
		var mult := modifiers["enemy_hp_mult"]
		modifier_text += "Enemy HP: %+d%% " % int((mult - 1.0) * 100)
	
	if modifiers.get("enemy_dmg_mult", 1.0) != 1.0:
		var mult := modifiers["enemy_dmg_mult"]
		modifier_text += "Enemy Damage: %+d%% " % int((mult - 1.0) * 100)
	
	if modifiers.get("loot_mult", 1.0) != 1.0:
		var mult := modifiers["loot_mult"]
		modifier_text += "Loot: %+d%% " % int((mult - 1.0) * 100)
	
	var rewards := difficulty_data["rewards"]
	if rewards.get("score_multiplier", 1.0) != 1.0:
		var mult := rewards["score_multiplier"]
		modifier_text += "Score: x%.1f " % mult
	
	modifier_text += "[/font_size]"
	
	if modifier_text != "[font_size=12][/font_size]":
		var modifier_label := RichTextLabel.new()
		modifier_label.text = modifier_text
		modifier_label.custom_minimum_size.y = 30
		modifier_label.fit_content = true
		container.add_child(modifier_label)
	
	var separator := HSeparator.new()
	container.add_child(separator)
	
	return container

func _create_special_modes_panel() -> Control:
	var panel := ScrollContainer.new()
	var vbox := VBoxContainer.new()
	panel.add_child(vbox)
	
	var info_label := RichTextLabel.new()
	info_label.text = "[center]Special Game Modes[/center]\n"
	info_label.text += "Unique ways to experience Dungeon Crawler Carl with different rules and objectives."
	info_label.custom_minimum_size.y = 80
	info_label.fit_content = true
	vbox.add_child(info_label)
	
	var special_group := ButtonGroup.new()
	
	# Add "Normal Mode" option
	var normal_option := _create_special_mode_option({
		"id": "normal",
		"name": "Normal Mode", 
		"description": "The standard Dungeon Crawler Carl experience.",
		"features": [],
		"scoring": "standard"
	}, special_group, true)
	vbox.add_child(normal_option)
	
	for special_data in game_modes.get_available_special_modes():
		var special_option := _create_special_mode_option(special_data, special_group)
		vbox.add_child(special_option)
	
	return panel

func _create_special_mode_option(special_data: Dictionary, group: ButtonGroup, is_normal: bool = false) -> Control:
	var container := VBoxContainer.new()
	container.add_theme_constant_override("separation", 8)
	
	var radio := CheckBox.new()
	radio.text = special_data["name"]
	radio.button_group = group
	radio.toggled.connect(_on_special_mode_selected.bind(special_data["id"]))
	
	if is_normal:
		radio.button_pressed = true
	
	container.add_child(radio)
	
	var desc_label := RichTextLabel.new()
	desc_label.text = "[color=gray]" + special_data["description"] + "[/color]"
	desc_label.custom_minimum_size.y = 40
	desc_label.fit_content = true
	container.add_child(desc_label)
	
	# Show features
	var features := special_data.get("features", [])
	if features.size() > 0:
		var feature_text := "[font_size=12][color=yellow]Features: "
		for i in range(features.size()):
			var feature := str(features[i]).replace("_", " ").capitalize()
			feature_text += feature
			if i < features.size() - 1:
				feature_text += ", "
		feature_text += "[/color][/font_size]"
		
		var feature_label := RichTextLabel.new()
		feature_label.text = feature_text
		feature_label.custom_minimum_size.y = 30
		feature_label.fit_content = true
		container.add_child(feature_label)
	
	# Show scoring type
	var scoring := special_data.get("scoring", "standard")
	if scoring != "standard":
		var scoring_text := "[font_size=12][color=cyan]Scoring: " + scoring.replace("_", " ").capitalize() + "[/color][/font_size]"
		var scoring_label := RichTextLabel.new()
		scoring_label.text = scoring_text
		scoring_label.custom_minimum_size.y = 25
		scoring_label.fit_content = true
		container.add_child(scoring_label)
	
	var separator := HSeparator.new()
	container.add_child(separator)
	
	return container

func _create_new_game_plus_panel() -> Control:
	var panel := ScrollContainer.new()
	var vbox := VBoxContainer.new()
	panel.add_child(vbox)
	
	if not game_modes.new_game_plus_unlocked:
		var locked_label := RichTextLabel.new()
		locked_label.text = "[center][color=red]New Game Plus is locked[/color][/center]\n"
		locked_label.text += "Complete the game once to unlock New Game Plus mode.\n\n"
		locked_label.text += "New Game Plus allows you to restart with some progress carried over and provides new challenges!"
		locked_label.custom_minimum_size.y = 200
		locked_label.fit_content = true
		vbox.add_child(locked_label)
		return panel
	
	var info_label := RichTextLabel.new()
	info_label.text = "[center][color=gold]New Game Plus Available![/color][/center]\n"
	info_label.text += "Start a new adventure with carried-over progress and enhanced challenges.\n"
	info_label.text += "Current NG+ Completions: " + str(game_modes.ng_plus_completions)
	info_label.custom_minimum_size.y = 100
	info_label.fit_content = true
	vbox.add_child(info_label)
	
	var ng_plus_checkbox := CheckBox.new()
	ng_plus_checkbox.text = "Enable New Game Plus"
	ng_plus_checkbox.toggled.connect(_on_new_game_plus_toggled)
	vbox.add_child(ng_plus_checkbox)
	
	# Show NG+ benefits
	var benefits_label := RichTextLabel.new()
	benefits_label.text = "[color=yellow]New Game Plus Benefits:[/color]\n"
	
	var features := game_modes.new_game_plus_features
	var bonuses := features["bonuses"]
	var ng_count := max(1, game_modes.ng_plus_completions + 1)
	
	benefits_label.text += "• Start at level " + str(bonuses["starting_level"] * ng_count) + "\n"
	benefits_label.text += "• +" + str(bonuses["bonus_stats"] * ng_count) + " to all stats\n"
	benefits_label.text += "• " + str(features["carry_over"]["gold"] * 100) + "% gold carried over\n"
	benefits_label.text += "• +" + str(bonuses["rare_item_chance"] * ng_count * 100) + "% rare item chance\n"
	benefits_label.text += "• " + str(bonuses["merchant_discount"] * ng_count * 100) + "% better merchant prices\n"
	
	if features["new_content"]["secret_floors"]:
		benefits_label.text += "• Access to secret floors and hidden content\n"
	
	benefits_label.custom_minimum_size.y = 150
	benefits_label.fit_content = true
	vbox.add_child(benefits_label)
	
	return panel

func _create_title_style() -> StyleBox:
	var style := StyleBoxFlat.new()
	style.bg_color = Color.BLACK
	style.border_width_bottom = 2
	style.border_color = Color.GOLD
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _on_difficulty_selected(difficulty_id: String, pressed: bool) -> void:
	if pressed:
		selected_difficulty = difficulty_id
		print("Selected difficulty: " + difficulty_id)

func _on_special_mode_selected(mode_id: String, pressed: bool) -> void:
	if pressed:
		selected_game_mode = mode_id
		print("Selected game mode: " + mode_id)

func _on_new_game_plus_toggled(pressed: bool) -> void:
	is_new_game_plus = pressed
	print("New Game Plus: " + ("Enabled" if pressed else "Disabled"))

func _on_start_pressed() -> void:
	# Show confirmation with details
	var confirmation_text := "Start game with the following settings:\n\n"
	
	if is_new_game_plus:
		confirmation_text += "Mode: New Game Plus\n"
	else:
		confirmation_text += "Mode: New Game\n"
	
	confirmation_text += "Game Type: " + _get_mode_name(selected_game_mode) + "\n"
	confirmation_text += "Difficulty: " + _get_difficulty_name(selected_difficulty) + "\n"
	
	if is_new_game_plus and game_modes.new_game_plus_unlocked:
		confirmation_text += "\nNew Game Plus benefits will be applied."
	elif is_new_game_plus and not game_modes.new_game_plus_unlocked:
		confirmation_text += "\n[color=red]Warning: New Game Plus is not unlocked![/color]"
		is_new_game_plus = false
	
	confirmation_dialog.dialog_text = confirmation_text
	confirmation_dialog.popup_centered()

func _on_confirmed() -> void:
	# Apply selected modes
	if not game_modes.set_difficulty_mode(selected_difficulty):
		print("Failed to set difficulty mode!")
		return
	
	if selected_game_mode != "normal":
		if not game_modes.set_special_mode(selected_game_mode):
			print("Failed to set special mode!")
			return
	
	# Start New Game Plus if selected
	if is_new_game_plus:
		if not game_modes.start_new_game_plus():
			print("Failed to start New Game Plus!")
			return
	
	mode_selected.emit(selected_game_mode, selected_difficulty, is_new_game_plus)
	queue_free()

func _on_cancel_pressed() -> void:
	ui_closed.emit()
	queue_free()

func _get_mode_name(mode_id: String) -> String:
	if mode_id == "normal":
		return "Normal Mode"
	
	for special_data in game_modes.get_available_special_modes():
		if special_data["id"] == mode_id:
			return special_data["name"]
	
	return "Unknown Mode"

func _get_difficulty_name(difficulty_id: String) -> String:
	for difficulty_data in game_modes.get_available_difficulties():
		if difficulty_data["id"] == difficulty_id:
			return difficulty_data["name"]
	
	return "Unknown Difficulty"

func refresh_ui() -> void:
	if not game_modes:
		return
	
	# Refresh all panels to show current unlock states
	if difficulty_panel:
		_refresh_difficulty_panel()
	
	if special_modes_panel:
		_refresh_special_modes_panel()
	
	if new_game_plus_panel:
		_refresh_new_game_plus_panel()

func _refresh_difficulty_panel() -> void:
	# Remove old content and recreate
	for child in difficulty_panel.get_children():
		child.queue_free()
	
	await get_tree().process_frame
	
	var vbox := VBoxContainer.new()
	difficulty_panel.add_child(vbox)
	
	var info_label := RichTextLabel.new()
	info_label.text = "[center]Choose your difficulty level[/center]\n"
	info_label.text += "Difficulty affects enemy strength, loot rates, and scoring multipliers."
	info_label.custom_minimum_size.y = 80
	info_label.fit_content = true
	vbox.add_child(info_label)
	
	var difficulty_group := ButtonGroup.new()
	
	for difficulty_data in game_modes.get_available_difficulties():
		var difficulty_option := _create_difficulty_option(difficulty_data, difficulty_group)
		vbox.add_child(difficulty_option)

func _refresh_special_modes_panel() -> void:
	# Similar refresh logic for special modes panel
	pass

func _refresh_new_game_plus_panel() -> void:
	# Similar refresh logic for NG+ panel  
	pass

func show_daily_challenge() -> void:
	var challenge := game_modes.generate_daily_challenge()
	
	var dialog := AcceptDialog.new()
	dialog.title = "Daily Challenge"
	
	var label := RichTextLabel.new()
	label.text = "[center][color=gold]" + challenge["description"] + "[/color][/center]\n\n"
	label.text += "[color=yellow]Date:[/color] " + challenge["date"] + "\n"
	label.text += "[color=yellow]Seed:[/color] " + str(challenge["seed"]) + "\n\n"
	
	label.text += "[color=cyan]Challenge Rules:[/color]\n"
	for rule in challenge["rules"]:
		label.text += "• " + rule.replace("_", " ").capitalize() + "\n"
	
	label.text += "\n[color=gray]Complete the daily challenge to compete on the leaderboard![/color]"
	
	label.custom_minimum_size = Vector2(400, 300)
	label.fit_content = true
	
	dialog.add_child(label)
	add_child(dialog)
	dialog.popup_centered()

func open_mode_selection() -> void:
	show()
	refresh_ui()

# Static helper to create and show the UI
static func show_game_mode_selection(parent: Node) -> GameModeUI:
	var ui := preload("res://scripts/GameModeUI.gd").new()
	parent.add_child(ui)
	ui.open_mode_selection()
	return ui