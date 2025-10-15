extends Control
class_name EnhancedHUD

## Enhanced HUD System for Dungeon Crawler Carl
## Provides a modern, responsive, and visually appealing interface

signal inventory_opened()
signal inventory_closed()
signal shop_opened()
signal menu_opened()
signal item_used(item_data: Dictionary)
signal ability_activated(ability_name: String)

# UI Systems
var responsive_ui: ResponsiveUI
var ui_theme: UITheme
var pixel_art: PixelArtManager

# HUD Components
var health_display: EnhancedHealthDisplay
var stats_panel: EnhancedStatsPanel
var inventory_overlay: EnhancedInventoryOverlay
var minimap: EnhancedMinimap
var action_bar: EnhancedActionBar
var message_feed: EnhancedMessageFeed
var notification_manager: NotificationManager

# Data
var player_data: Dictionary
var current_floor: int = 1
var is_inventory_open := false

func _ready() -> void:
	setup_ui_systems()
	create_hud_components()
	connect_signals()
	
	# Set as top level
	set_process_mode(Node.PROCESS_MODE_ALWAYS)

func setup_ui_systems() -> void:
	responsive_ui = ResponsiveUI.new()
	ui_theme = UITheme.new()
	pixel_art = PixelArtManager.new()
	
	add_child(responsive_ui)
	add_child(pixel_art)

func create_hud_components() -> void:
	# Set up main HUD layout
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Create main container
	var main_container := Control.new()
	main_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main_container.name = "MainContainer"
	add_child(main_container)
	
	# Health and stats (top-left)
	health_display = EnhancedHealthDisplay.new()
	health_display.setup(responsive_ui, ui_theme, pixel_art)
	health_display.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	health_display.position = Vector2(16, 16)
	main_container.add_child(health_display)
	
	# Stats panel (top-right)
	stats_panel = EnhancedStatsPanel.new()
	stats_panel.setup(responsive_ui, ui_theme, pixel_art)
	stats_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	stats_panel.position = Vector2(-200, 16)
	main_container.add_child(stats_panel)
	
	# Action bar (bottom)
	action_bar = EnhancedActionBar.new()
	action_bar.setup(responsive_ui, ui_theme, pixel_art)
	action_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	action_bar.position.y = -80
	main_container.add_child(action_bar)
	
	# Message feed (bottom-left)
	message_feed = EnhancedMessageFeed.new()
	message_feed.setup(responsive_ui, ui_theme)
	message_feed.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	message_feed.position = Vector2(16, -200)
	main_container.add_child(message_feed)
	
	# Minimap (bottom-right)
	minimap = EnhancedMinimap.new()
	minimap.setup(responsive_ui, ui_theme, pixel_art)
	minimap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	minimap.position = Vector2(-200, -200)
	main_container.add_child(minimap)
	
	# Inventory overlay (initially hidden)
	inventory_overlay = EnhancedInventoryOverlay.new()
	inventory_overlay.setup(responsive_ui, ui_theme, pixel_art)
	inventory_overlay.visible = false
	main_container.add_child(inventory_overlay)
	
	# Notification manager
	notification_manager = NotificationManager.new()
	notification_manager.setup(responsive_ui, ui_theme)
	main_container.add_child(notification_manager)

func connect_signals() -> void:
	if action_bar:
		action_bar.inventory_requested.connect(_on_inventory_requested)
		action_bar.menu_requested.connect(_on_menu_requested)
		action_bar.ability_used.connect(_on_ability_used)
	
	if inventory_overlay:
		inventory_overlay.inventory_closed.connect(_on_inventory_closed)
		inventory_overlay.item_used.connect(_on_item_used)

func update_player_data(data: Dictionary) -> void:
	player_data = data
	
	# Update all components
	if health_display:
		health_display.update_health(
			data.get("hp", 100), 
			data.get("max_hp", 100)
		)
	
	if stats_panel:
		stats_panel.update_stats(data)
	
	if action_bar:
		action_bar.update_abilities(data)
	
	if inventory_overlay:
		inventory_overlay.update_inventory(data.get("inventory", []))

func update_floor_info(floor: int, floor_name: String = "") -> void:
	current_floor = floor
	
	if stats_panel:
		stats_panel.update_floor(floor, floor_name)
	
	if minimap:
		minimap.update_floor(floor)

func add_message(text: String, type: String = "info") -> void:
	if message_feed:
		message_feed.add_message(text, type)

func show_notification(title: String, message: String, type: String = "info") -> void:
	if notification_manager:
		notification_manager.show_notification(title, message, type)

func _on_inventory_requested() -> void:
	toggle_inventory()

func toggle_inventory() -> void:
	if is_inventory_open:
		close_inventory()
	else:
		open_inventory()

func open_inventory() -> void:
	if not inventory_overlay:
		return
	
	is_inventory_open = true
	inventory_overlay.visible = true
	inventory_overlay.update_inventory(player_data.get("inventory", []))
	
	# Animate in
	responsive_ui.animate_component_in(inventory_overlay, "slide_up")
	
	# Pause game
	get_tree().paused = true
	
	inventory_opened.emit()

func close_inventory() -> void:
	if not inventory_overlay:
		return
	
	is_inventory_open = false
	inventory_overlay.visible = false
	
	# Resume game
	get_tree().paused = false
	
	inventory_closed.emit()

func _on_inventory_closed() -> void:
	close_inventory()

func _on_item_used(item_data: Dictionary) -> void:
	item_used.emit(item_data)

func _on_menu_requested() -> void:
	menu_opened.emit()

func _on_ability_used(ability_name: String) -> void:
	ability_activated.emit(ability_name)

# Component Classes

class EnhancedHealthDisplay extends Control:
	var health_bar: ProgressBar
	var mana_bar: ProgressBar
	var health_label: Label
	var mana_label: Label
	var health_icon: Sprite2D
	var mana_icon: Sprite2D
	var damage_popup_scene: PackedScene
	var responsive_ui: ResponsiveUI
	var ui_theme: UITheme
	var pixel_art: PixelArtManager
	
	func setup(resp_ui: ResponsiveUI, theme: UITheme, pixel_art_mgr: PixelArtManager) -> void:
		responsive_ui = resp_ui
		ui_theme = theme
		pixel_art = pixel_art_mgr
		
		custom_minimum_size = Vector2(250, 80)
		create_health_display()
	
	func create_health_display() -> void:
		# Background panel
		var bg_panel := ui_theme.create_panel()
		bg_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg_panel)
		
		var vbox := VBoxContainer.new()
		vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vbox.add_theme_constant_override("separation", 8)
		bg_panel.add_child(vbox)
		
		# Health row
		var health_row := HBoxContainer.new()
		vbox.add_child(health_row)
		
		# Health icon
		health_icon = Sprite2D.new()
		var heart_texture := pixel_art.get_sprite("icon_hp")
		if heart_texture:
			health_icon.texture = heart_texture
			health_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		health_row.add_child(health_icon)
		
		# Health bar
		health_bar = ui_theme.create_progress_bar(100, "hp_color")
		health_bar.custom_minimum_size.x = 150
		health_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		health_row.add_child(health_bar)
		
		# Health text
		health_label = ui_theme.create_label("100/100", "body", "text_primary")
		health_label.custom_minimum_size.x = 60
		health_row.add_child(health_label)
		
		# Mana row
		var mana_row := HBoxContainer.new()
		vbox.add_child(mana_row)
		
		# Mana icon
		mana_icon = Sprite2D.new()
		var mana_texture := pixel_art.get_sprite("icon_mana")
		if mana_texture:
			mana_icon.texture = mana_texture
			mana_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mana_row.add_child(mana_icon)
		
		# Mana bar
		mana_bar = ui_theme.create_progress_bar(100, "mana_color")
		mana_bar.custom_minimum_size.x = 150
		mana_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mana_row.add_child(mana_bar)
		
		# Mana text
		mana_label = ui_theme.create_label("50/50", "body", "text_primary")
		mana_label.custom_minimum_size.x = 60
		mana_row.add_child(mana_label)
	
	func update_health(current_hp: int, max_hp: int, current_mana: int = 50, max_mana: int = 50) -> void:
		if health_bar:
			var old_value := health_bar.value
			health_bar.max_value = max_hp
			health_bar.value = current_hp
			health_label.text = "%d/%d" % [current_hp, max_hp]
			
			# Flash effect if taking damage
			if current_hp < old_value:
				flash_damage()
		
		if mana_bar:
			mana_bar.max_value = max_mana
			mana_bar.value = current_mana
			mana_label.text = "%d/%d" % [current_mana, max_mana]
	
	func flash_damage() -> void:
		var tween := create_tween()
		tween.tween_property(self, "modulate", Color.RED, 0.1)
		tween.tween_property(self, "modulate", Color.WHITE, 0.1)
	
	func show_damage_popup(damage: int, position: Vector2) -> void:
		var popup := DamagePopup.new()
		popup.setup(damage, position, ui_theme)
		get_parent().add_child(popup)

class EnhancedStatsPanel extends Control:
	var level_label: Label
	var xp_bar: ProgressBar
	var gold_label: Label
	var floor_label: Label
	var stats_container: VBoxContainer
	var responsive_ui: ResponsiveUI
	var ui_theme: UITheme
	var pixel_art: PixelArtManager
	
	func setup(resp_ui: ResponsiveUI, theme: UITheme, pixel_art_mgr: PixelArtManager) -> void:
		responsive_ui = resp_ui
		ui_theme = theme
		pixel_art = pixel_art_mgr
		
		custom_minimum_size = Vector2(180, 120)
		create_stats_panel()
	
	func create_stats_panel() -> void:
		# Background panel
		var bg_panel := ui_theme.create_panel()
		bg_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg_panel)
		
		stats_container = VBoxContainer.new()
		stats_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stats_container.add_theme_constant_override("separation", 4)
		bg_panel.add_child(stats_container)
		
		# Level and XP
		var level_row := HBoxContainer.new()
		stats_container.add_child(level_row)
		
		level_label = ui_theme.create_label("Level 1", "body", "accent")
		level_row.add_child(level_label)
		
		xp_bar = ui_theme.create_progress_bar(100, "xp_color")
		xp_bar.custom_minimum_size.x = 100
		xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stats_container.add_child(xp_bar)
		
		# Gold
		var gold_row := HBoxContainer.new()
		stats_container.add_child(gold_row)
		
		var gold_icon := Sprite2D.new()
		var gold_texture := pixel_art.get_sprite("icon_gold")
		if gold_texture:
			gold_icon.texture = gold_texture
			gold_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gold_row.add_child(gold_icon)
		
		gold_label = ui_theme.create_label("0", "body", "text_primary")
		gold_row.add_child(gold_label)
		
		# Floor info
		floor_label = ui_theme.create_label("Floor 1", "body", "text_secondary")
		stats_container.add_child(floor_label)
	
	func update_stats(player_data: Dictionary) -> void:
		var level := player_data.get("level", 1)
		var xp := player_data.get("xp", 0)
		var xp_to_next := player_data.get("xp_to_next", 100)
		var gold := player_data.get("gold", 0)
		
		if level_label:
			level_label.text = "Level %d" % level
		
		if xp_bar:
			xp_bar.max_value = xp_to_next
			xp_bar.value = xp
		
		if gold_label:
			gold_label.text = str(gold)
	
	func update_floor(floor: int, floor_name: String = "") -> void:
		if floor_label:
			if floor_name != "":
				floor_label.text = "Floor %d: %s" % [floor, floor_name]
			else:
				floor_label.text = "Floor %d" % floor

class EnhancedInventoryOverlay extends Control:
	var inventory_grid: GridContainer
	var equipment_panel: Panel
	var item_details_panel: Panel
	var inventory_items: Array[Dictionary]
	var selected_item: Dictionary
	var responsive_ui: ResponsiveUI
	var ui_theme: UITheme
	var pixel_art: PixelArtManager
	
	signal inventory_closed()
	signal item_used(item_data: Dictionary)
	
	func setup(resp_ui: ResponsiveUI, theme: UITheme, pixel_art_mgr: PixelArtManager) -> void:
		responsive_ui = resp_ui
		ui_theme = theme
		pixel_art = pixel_art_mgr
		
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		create_inventory_ui()
	
	func create_inventory_ui() -> void:
		# Semi-transparent background
		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.7)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
		
		# Main inventory panel
		var main_panel := ui_theme.create_panel()
		main_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		main_panel.custom_minimum_size = Vector2(800, 600)
		add_child(main_panel)
		
		var main_vbox := VBoxContainer.new()
		main_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		main_panel.add_child(main_vbox)
		
		# Header
		var header := HBoxContainer.new()
		main_vbox.add_child(header)
		
		var title := ui_theme.create_label("Inventory", "heading", "accent")
		header.add_child(title)
		
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(spacer)
		
		var close_btn := ui_theme.create_button("✕", "small", "secondary")
		close_btn.pressed.connect(_on_close_pressed)
		header.add_child(close_btn)
		
		var separator := HSeparator.new()
		main_vbox.add_child(separator)
		
		# Content area
		var content_hbox := HBoxContainer.new()
		content_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		main_vbox.add_child(content_hbox)
		
		# Equipment panel (left)
		equipment_panel = create_equipment_panel()
		content_hbox.add_child(equipment_panel)
		
		# Inventory grid (center)
		var inventory_scroll := ScrollContainer.new()
		inventory_scroll.custom_minimum_size.x = 400
		inventory_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inventory_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		content_hbox.add_child(inventory_scroll)
		
		inventory_grid = GridContainer.new()
		inventory_grid.columns = 8
		inventory_scroll.add_child(inventory_grid)
		
		# Item details panel (right)
		item_details_panel = create_item_details_panel()
		content_hbox.add_child(item_details_panel)
	
	func create_equipment_panel() -> Panel:
		var panel := ui_theme.create_panel()
		panel.custom_minimum_size.x = 180
		
		var vbox := VBoxContainer.new()
		vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		panel.add_child(vbox)
		
		var title := ui_theme.create_label("Equipment", "heading", "accent")
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(title)
		
		# Equipment slots
		var slots := ["Weapon", "Armor", "Trinket"]
		for slot_name in slots:
			var slot_container := VBoxContainer.new()
			vbox.add_child(slot_container)
			
			var label := ui_theme.create_label(slot_name, "body", "text_secondary")
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			slot_container.add_child(label)
			
			var slot_btn := Button.new()
			slot_btn.custom_minimum_size = Vector2(64, 64)
			slot_btn.text = "Empty"
			slot_container.add_child(slot_btn)
		
		return panel
	
	func create_item_details_panel() -> Panel:
		var panel := ui_theme.create_panel()
		panel.custom_minimum_size.x = 200
		
		var vbox := VBoxContainer.new()
		vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		panel.add_child(vbox)
		
		var title := ui_theme.create_label("Item Details", "heading", "accent")
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(title)
		
		var details_label := ui_theme.create_rich_label("Select an item to view details")
		details_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vbox.add_child(details_label)
		
		return panel
	
	func update_inventory(items: Array) -> void:
		inventory_items.clear()
		for item in items:
			if typeof(item) == TYPE_DICTIONARY:
				inventory_items.append(item)
		
		refresh_inventory_grid()
	
	func refresh_inventory_grid() -> void:
		# Clear existing items
		for child in inventory_grid.get_children():
			child.queue_free()
		
		# Add inventory items
		for item in inventory_items:
			var item_slot := create_inventory_item_slot(item)
			inventory_grid.add_child(item_slot)
		
		# Fill remaining slots
		var max_slots := 40
		var remaining_slots := max_slots - inventory_items.size()
		for i in range(remaining_slots):
			var empty_slot := create_empty_item_slot()
			inventory_grid.add_child(empty_slot)
	
	func create_inventory_item_slot(item_data: Dictionary) -> Control:
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(48, 48)
		
		# Set item icon if available
		var item_name := item_data.get("name", "unknown")
		var texture := pixel_art.get_sprite(item_name.to_lower())
		if texture:
			var icon := ImageTexture.new()
			slot.icon = texture
		else:
			slot.text = item_name.substr(0, 2).to_upper()
		
		slot.tooltip_text = _get_item_tooltip(item_data)
		slot.pressed.connect(_on_item_selected.bind(item_data))
		
		return slot
	
	func create_empty_item_slot() -> Control:
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(48, 48)
		slot.disabled = true
		slot.modulate = Color(0.5, 0.5, 0.5, 0.5)
		
		return slot
	
	func _get_item_tooltip(item_data: Dictionary) -> String:
		var tooltip := item_data.get("name", "Unknown Item")
		if item_data.has("description"):
			tooltip += "\n" + item_data["description"]
		if item_data.has("value"):
			tooltip += "\nValue: %d gold" % item_data["value"]
		return tooltip
	
	func _on_item_selected(item_data: Dictionary) -> void:
		selected_item = item_data
		_show_item_details(item_data)
	
	func _show_item_details(item_data: Dictionary) -> void:
		if not item_details_panel:
			return
		
		# Update details panel content
		for child in item_details_panel.get_children():
			if child is RichTextLabel:
				var details := "[b]%s[/b]\n" % item_data.get("name", "Unknown")
				details += item_data.get("description", "No description available") + "\n\n"
				
				if item_data.has("stats"):
					details += "[color=yellow]Stats:[/color]\n"
					var stats := item_data["stats"]
					for stat in stats:
						details += "%s: %s\n" % [stat, stats[stat]]
					details += "\n"
				
				if item_data.has("value"):
					details += "[color=gold]Value: %d gold[/color]\n" % item_data["value"]
				
				child.text = details
				
				# Add use button if item is consumable
				if item_data.get("consumable", false):
					var use_btn := ui_theme.create_button("Use Item", "medium", "primary")
					use_btn.pressed.connect(_on_use_item.bind(item_data))
					item_details_panel.add_child(use_btn)
	
	func _on_use_item(item_data: Dictionary) -> void:
		item_used.emit(item_data)
	
	func _on_close_pressed() -> void:
		inventory_closed.emit()

class EnhancedActionBar extends Control:
	var ability_buttons: Array[Button]
	var inventory_btn: Button
	var menu_btn: Button
	var responsive_ui: ResponsiveUI
	var ui_theme: UITheme
	var pixel_art: PixelArtManager
	
	signal inventory_requested()
	signal menu_requested()
	signal ability_used(ability_name: String)
	
	func setup(resp_ui: ResponsiveUI, theme: UITheme, pixel_art_mgr: PixelArtManager) -> void:
		responsive_ui = resp_ui
		ui_theme = theme
		pixel_art = pixel_art_mgr
		
		custom_minimum_size.y = 60
		create_action_bar()
	
	func create_action_bar() -> void:
		# Background panel
		var bg_panel := ui_theme.create_panel()
		bg_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg_panel)
		
		var hbox := HBoxContainer.new()
		hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hbox.add_theme_constant_override("separation", 8)
		bg_panel.add_child(hbox)
		
		# Ability buttons (left side)
		for i in range(5):
			var btn := ui_theme.create_button(str(i + 1), "medium", "secondary")
			btn.custom_minimum_size = Vector2(48, 48)
			btn.pressed.connect(_on_ability_pressed.bind(i))
			ability_buttons.append(btn)
			hbox.add_child(btn)
		
		# Spacer
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(spacer)
		
		# Inventory button
		inventory_btn = ui_theme.create_animated_button("Inventory", "large")
		inventory_btn.pressed.connect(_on_inventory_pressed)
		hbox.add_child(inventory_btn)
		
		# Menu button
		menu_btn = ui_theme.create_animated_button("Menu", "medium")
		menu_btn.pressed.connect(_on_menu_pressed)
		hbox.add_child(menu_btn)
	
	func update_abilities(player_data: Dictionary) -> void:
		var abilities := player_data.get("abilities", [])
		
		for i in range(ability_buttons.size()):
			var btn := ability_buttons[i]
			if i < abilities.size():
				var ability := abilities[i]
				btn.text = ability.get("name", "Ability")
				btn.disabled = false
			else:
				btn.text = str(i + 1)
				btn.disabled = true
	
	func _on_ability_pressed(index: int) -> void:
		ability_used.emit("ability_%d" % index)
	
	func _on_inventory_pressed() -> void:
		inventory_requested.emit()
	
	func _on_menu_pressed() -> void:
		menu_requested.emit()

class EnhancedMessageFeed extends Control:
	var message_log: RichTextLabel
	var scroll_container: ScrollContainer
	var message_history: Array[Dictionary]
	var max_messages := 50
	var responsive_ui: ResponsiveUI
	var ui_theme: UITheme
	
	func setup(resp_ui: ResponsiveUI, theme: UITheme) -> void:
		responsive_ui = resp_ui
		ui_theme = theme
		
		custom_minimum_size = Vector2(300, 150)
		create_message_feed()
	
	func create_message_feed() -> void:
		# Background panel
		var bg_panel := ui_theme.create_panel()
		bg_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg_panel)
		
		scroll_container = ScrollContainer.new()
		scroll_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_panel.add_child(scroll_container)
		
		message_log = ui_theme.create_rich_label()
		message_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		message_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll_container.add_child(message_log)
	
	func add_message(text: String, type: String = "info") -> void:
		var timestamp := Time.get_time_string_from_system()
		var color := _get_message_color(type)
		
		var message := {
			"text": text,
			"type": type,
			"timestamp": timestamp,
			"color": color
		}
		
		message_history.append(message)
		
		# Remove old messages if we have too many
		if message_history.size() > max_messages:
			message_history.pop_front()
		
		_refresh_message_display()
	
	func _get_message_color(type: String) -> Color:
		match type:
			"combat": return Color.RED
			"loot": return Color.GOLD
			"level": return Color.GREEN
			"info": return Color.WHITE
			"warning": return Color.ORANGE
			"error": return Color.RED
			_: return Color.WHITE
	
	func _refresh_message_display() -> void:
		var display_text := ""
		
		for message in message_history:
			var color_hex := message.color.to_html()
			display_text += "[color=#%s]%s[/color]\n" % [color_hex, message.text]
		
		message_log.text = display_text
		
		# Auto-scroll to bottom
		call_deferred("_scroll_to_bottom")
	
	func _scroll_to_bottom() -> void:
		if scroll_container:
			scroll_container.scroll_vertical = scroll_container.get_v_scroll_bar().max_value

class EnhancedMinimap extends Control:
	var minimap_texture: ImageTexture
	var minimap_image: Image
	var player_position: Vector2
	var map_data: Array
	var responsive_ui: ResponsiveUI
	var ui_theme: UITheme
	var pixel_art: PixelArtManager
	
	func setup(resp_ui: ResponsiveUI, theme: UITheme, pixel_art_mgr: PixelArtManager) -> void:
		responsive_ui = resp_ui
		ui_theme = theme
		pixel_art = pixel_art_mgr
		
		custom_minimum_size = Vector2(150, 150)
		create_minimap()
	
	func create_minimap() -> void:
		# Background panel
		var bg_panel := ui_theme.create_panel()
		bg_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg_panel)
		
		# Minimap display
		var minimap_display := TextureRect.new()
		minimap_display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		minimap_display.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		minimap_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg_panel.add_child(minimap_display)
		
		# Initialize minimap image
		minimap_image = Image.create(50, 50, false, Image.FORMAT_RGBA8)
		minimap_image.fill(Color.BLACK)
		minimap_texture = ImageTexture.create_from_image(minimap_image)
		minimap_display.texture = minimap_texture
	
	func update_map_data(map: Array) -> void:
		map_data = map
		_generate_minimap()
	
	func update_player_position(pos: Vector2) -> void:
		player_position = pos
		_generate_minimap()
	
	func update_floor(floor: int) -> void:
		# Reset minimap for new floor
		minimap_image.fill(Color.BLACK)
		minimap_texture.update(minimap_image)
	
	func _generate_minimap() -> void:
		if map_data.is_empty():
			return
		
		# Generate minimap based on map data
		for y in range(map_data.size()):
			var row = map_data[y]
			if row is Array:
				for x in range(row.size()):
					var tile = row[x]
					var color := _get_tile_color(tile)
					
					if x < minimap_image.get_width() and y < minimap_image.get_height():
						minimap_image.set_pixel(x, y, color)
		
		# Draw player position
		var player_x := int(player_position.x)
		var player_y := int(player_position.y)
		if player_x >= 0 and player_x < minimap_image.get_width() and player_y >= 0 and player_y < minimap_image.get_height():
			minimap_image.set_pixel(player_x, player_y, Color.CYAN)
		
		minimap_texture.update(minimap_image)
	
	func _get_tile_color(tile_type: int) -> Color:
		match tile_type:
			0: return Color.BLACK       # Wall/Empty
			1: return Color.GRAY        # Floor
			2: return Color.BROWN       # Door
			3: return Color.YELLOW      # Treasure
			4: return Color.BLUE        # Water
			5: return Color.RED         # Trap
			6: return Color.GREEN       # Exit
			_: return Color.GRAY

class NotificationManager extends Control:
	var notification_queue: Array[Dictionary]
	var active_notifications: Array[Control]
	var max_notifications := 3
	var responsive_ui: ResponsiveUI
	var ui_theme: UITheme
	
	func setup(resp_ui: ResponsiveUI, theme: UITheme) -> void:
		responsive_ui = resp_ui
		ui_theme = theme
		
		set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		position = Vector2(-320, 80)
		custom_minimum_size = Vector2(300, 400)
	
	func show_notification(title: String, message: String, type: String = "info", duration: float = 5.0) -> void:
		var notification_data := {
			"title": title,
			"message": message,
			"type": type,
			"duration": duration
		}
		
		notification_queue.append(notification_data)
		_process_notification_queue()
	
	func _process_notification_queue() -> void:
		while notification_queue.size() > 0 and active_notifications.size() < max_notifications:
			var data := notification_queue.pop_front()
			_create_notification(data)
	
	func _create_notification(data: Dictionary) -> void:
		var notification := responsive_ui.create_responsive_notification(
			data.title, data.message, data.type
		)
		
		# Position notification
		var y_offset := active_notifications.size() * 80
		notification.position.y = y_offset
		
		add_child(notification)
		active_notifications.append(notification)
		
		# Animate in
		responsive_ui.animate_component_in(notification, "slide_from_side")
		
		# Connect close signal
		notification.notification_closed.connect(_on_notification_closed.bind(notification))
	
	func _on_notification_closed(notification: Control) -> void:
		if notification in active_notifications:
			active_notifications.erase(notification)
		
		_reposition_notifications()
		_process_notification_queue()
	
	func _reposition_notifications() -> void:
		for i in range(active_notifications.size()):
			var notification := active_notifications[i]
			var target_y := i * 80
			
			var tween := create_tween()
			tween.tween_property(notification, "position:y", target_y, 0.2)

class DamagePopup extends Control:
	var damage_amount: int
	var damage_label: Label
	var ui_theme: UITheme
	
	func setup(damage: int, pos: Vector2, theme: UITheme) -> void:
		damage_amount = damage
		ui_theme = theme
		position = pos
		
		damage_label = ui_theme.create_label("-%d" % damage, "heading", "error")
		damage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(damage_label)
		
		_animate_popup()
	
	func _animate_popup() -> void:
		var tween := create_tween()
		tween.set_parallel(true)
		
		# Move up and fade out
		tween.tween_property(self, "position:y", position.y - 50, 1.0)
		tween.tween_property(self, "modulate:a", 0.0, 1.0)
		
		tween.finished.connect(queue_free)