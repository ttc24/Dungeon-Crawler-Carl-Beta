extends Control
class_name ResponsiveUI

## Responsive UI Component System for Dungeon Crawler Carl
## Provides adaptive UI components that work across different screen sizes

signal component_created(component_name: String, component: Control)
signal layout_changed(new_size: Vector2)
signal animation_completed(component: Control, animation_name: String)

# UI Theme reference
var ui_theme: UITheme
var pixel_art: PixelArtManager

# Responsive breakpoints
enum ScreenSize {
	MOBILE,      # < 768px
	TABLET,      # 768px - 1024px
	DESKTOP,     # 1024px - 1440px
	LARGE        # > 1440px
}

var current_screen_size: ScreenSize
var screen_dimensions: Vector2

# Layout configurations for different screen sizes
var layout_configs := {
	ScreenSize.MOBILE: {
		"margin": 8,
		"padding": 12,
		"button_height": 44,
		"font_scale": 0.9,
		"icon_size": 24,
		"panel_spacing": 8
	},
	
	ScreenSize.TABLET: {
		"margin": 16,
		"padding": 16,
		"button_height": 40,
		"font_scale": 1.0,
		"icon_size": 32,
		"panel_spacing": 12
	},
	
	ScreenSize.DESKTOP: {
		"margin": 24,
		"padding": 20,
		"button_height": 36,
		"font_scale": 1.0,
		"icon_size": 32,
		"panel_spacing": 16
	},
	
	ScreenSize.LARGE: {
		"margin": 32,
		"padding": 24,
		"button_height": 40,
		"font_scale": 1.1,
		"icon_size": 40,
		"panel_spacing": 20
	}
}

func _ready() -> void:
	# Initialize systems
	ui_theme = UITheme.new()
	pixel_art = PixelArtManager.new()
	add_child(pixel_art)
	
	# Connect to screen size changes
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	
	# Initial layout setup
	_update_screen_size()
	setup_responsive_layout()

func _on_viewport_size_changed() -> void:
	_update_screen_size()
	_refresh_responsive_layout()

func _update_screen_size() -> void:
	screen_dimensions = get_viewport().size
	var width := screen_dimensions.x
	
	var new_screen_size: ScreenSize
	if width < 768:
		new_screen_size = ScreenSize.MOBILE
	elif width < 1024:
		new_screen_size = ScreenSize.TABLET
	elif width < 1440:
		new_screen_size = ScreenSize.DESKTOP
	else:
		new_screen_size = ScreenSize.LARGE
	
	if new_screen_size != current_screen_size:
		current_screen_size = new_screen_size
		layout_changed.emit(screen_dimensions)

func get_current_config() -> Dictionary:
	return layout_configs.get(current_screen_size, layout_configs[ScreenSize.DESKTOP])

func setup_responsive_layout() -> void:
	print("Setting up responsive layout for screen size: %s (%dx%d)" % [
		_get_screen_size_name(), screen_dimensions.x, screen_dimensions.y
	])

func _refresh_responsive_layout() -> void:
	# Update all existing responsive components
	_update_all_components()

func _update_all_components() -> void:
	# Recursively update all responsive components
	_update_component_recursive(self)

func _update_component_recursive(node: Node) -> void:
	if node.has_method("_update_responsive"):
		node._update_responsive()
	
	for child in node.get_children():
		_update_component_recursive(child)

func _get_screen_size_name() -> String:
	match current_screen_size:
		ScreenSize.MOBILE: return "Mobile"
		ScreenSize.TABLET: return "Tablet" 
		ScreenSize.DESKTOP: return "Desktop"
		ScreenSize.LARGE: return "Large"
		_: return "Unknown"

# Responsive Component Creators
func create_responsive_button(text: String, callback: Callable, style: String = "primary") -> Control:
	var config := get_current_config()
	var container := ResponsiveContainer.new()
	
	var button := ui_theme.create_animated_button(text, "medium")
	button.custom_minimum_size.y = config["button_height"]
	button.pressed.connect(callback)
	
	container.add_child(button)
	container.set_responsive_config(config)
	
	component_created.emit("button", container)
	return container

func create_responsive_panel(title: String = "", collapsible: bool = false) -> ResponsivePanel:
	var panel := ResponsivePanel.new()
	panel.setup(title, collapsible, get_current_config(), ui_theme)
	
	component_created.emit("panel", panel)
	return panel

func create_responsive_inventory_grid(columns: int = 0) -> ResponsiveGridContainer:
	var grid := ResponsiveGridContainer.new()
	
	# Auto-determine columns based on screen size if not specified
	if columns == 0:
		match current_screen_size:
			ScreenSize.MOBILE: columns = 4
			ScreenSize.TABLET: columns = 6
			ScreenSize.DESKTOP: columns = 8
			ScreenSize.LARGE: columns = 10
	
	grid.setup_grid(columns, get_current_config())
	
	component_created.emit("inventory_grid", grid)
	return grid

func create_responsive_health_bar(current_hp: int, max_hp: int) -> ResponsiveHealthBar:
	var health_bar := ResponsiveHealthBar.new()
	health_bar.setup(current_hp, max_hp, get_current_config(), ui_theme, pixel_art)
	
	component_created.emit("health_bar", health_bar)
	return health_bar

func create_responsive_modal(title: String, content: String, size: Vector2 = Vector2.ZERO) -> ResponsiveModal:
	var modal := ResponsiveModal.new()
	
	# Auto-size modal based on screen size
	if size == Vector2.ZERO:
		var config := get_current_config()
		match current_screen_size:
			ScreenSize.MOBILE:
				size = Vector2(screen_dimensions.x * 0.9, screen_dimensions.y * 0.8)
			ScreenSize.TABLET:
				size = Vector2(600, 500)
			ScreenSize.DESKTOP:
				size = Vector2(700, 600)
			ScreenSize.LARGE:
				size = Vector2(800, 700)
	
	modal.setup(title, content, size, get_current_config(), ui_theme)
	
	component_created.emit("modal", modal)
	return modal

func create_responsive_notification(title: String, message: String, type: String = "info") -> ResponsiveNotification:
	var notification := ResponsiveNotification.new()
	notification.setup(title, message, type, get_current_config(), ui_theme)
	
	component_created.emit("notification", notification)
	return notification

func create_responsive_game_hud() -> ResponsiveHUD:
	var hud := ResponsiveHUD.new()
	hud.setup(get_current_config(), ui_theme, pixel_art)
	
	component_created.emit("hud", hud)
	return hud

# Animation helpers
func animate_component_in(component: Control, animation_type: String = "slide_up") -> void:
	match animation_type:
		"slide_up":
			_animate_slide_up(component)
		"fade_in":
			_animate_fade_in(component)
		"scale_in":
			_animate_scale_in(component)
		"slide_from_side":
			_animate_slide_from_side(component)

func _animate_slide_up(component: Control) -> void:
	var original_pos := component.position
	component.position.y += 50
	component.modulate.a = 0.0
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(component, "position:y", original_pos.y, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(component, "modulate:a", 1.0, 0.2)
	
	tween.finished.connect(_on_animation_finished.bind(component, "slide_up"))

func _animate_fade_in(component: Control) -> void:
	component.modulate.a = 0.0
	
	var tween := create_tween()
	tween.tween_property(component, "modulate:a", 1.0, 0.3)
	
	tween.finished.connect(_on_animation_finished.bind(component, "fade_in"))

func _animate_scale_in(component: Control) -> void:
	component.scale = Vector2.ZERO
	component.pivot_offset = component.size / 2
	
	var tween := create_tween()
	tween.tween_property(component, "scale", Vector2.ONE, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	
	tween.finished.connect(_on_animation_finished.bind(component, "scale_in"))

func _animate_slide_from_side(component: Control) -> void:
	var original_pos := component.position
	component.position.x -= screen_dimensions.x
	
	var tween := create_tween()
	tween.tween_property(component, "position:x", original_pos.x, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	tween.finished.connect(_on_animation_finished.bind(component, "slide_from_side"))

func _on_animation_finished(component: Control, animation_name: String) -> void:
	animation_completed.emit(component, animation_name)

# Component Classes

class ResponsiveContainer extends Container:
	var responsive_config: Dictionary
	
	func set_responsive_config(config: Dictionary) -> void:
		responsive_config = config
		_update_responsive()
	
	func _update_responsive() -> void:
		if responsive_config.is_empty():
			return
		
		# Update margins and padding
		add_theme_constant_override("margin_left", responsive_config.get("margin", 16))
		add_theme_constant_override("margin_right", responsive_config.get("margin", 16))
		add_theme_constant_override("margin_top", responsive_config.get("margin", 16))
		add_theme_constant_override("margin_bottom", responsive_config.get("margin", 16))

class ResponsivePanel extends Panel:
	var panel_title: String
	var is_collapsible: bool
	var is_collapsed := false
	var content_container: VBoxContainer
	var header_container: HBoxContainer
	var title_label: Label
	var collapse_button: Button
	var responsive_config: Dictionary
	var ui_theme_ref: UITheme
	
	func setup(title: String, collapsible: bool, config: Dictionary, theme: UITheme) -> void:
		panel_title = title
		is_collapsible = collapsible
		responsive_config = config
		ui_theme_ref = theme
		
		_create_panel_structure()
		_update_responsive()
	
	func _create_panel_structure() -> void:
		var main_vbox := VBoxContainer.new()
		add_child(main_vbox)
		
		# Header
		if panel_title != "" or is_collapsible:
			header_container = HBoxContainer.new()
			main_vbox.add_child(header_container)
			
			if panel_title != "":
				title_label = ui_theme_ref.create_label(panel_title, "heading", "accent")
				header_container.add_child(title_label)
			
			if is_collapsible:
				var spacer := Control.new()
				spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				header_container.add_child(spacer)
				
				collapse_button = ui_theme_ref.create_button("−", "small", "secondary")
				collapse_button.pressed.connect(_toggle_collapse)
				header_container.add_child(collapse_button)
		
		# Content area
		content_container = VBoxContainer.new()
		content_container.name = "Content"
		main_vbox.add_child(content_container)
	
	func _toggle_collapse() -> void:
		is_collapsed = !is_collapsed
		content_container.visible = !is_collapsed
		
		if collapse_button:
			collapse_button.text = "+" if is_collapsed else "−"
		
		# Animate the collapse/expand
		var tween := create_tween()
		var target_height := 0 if is_collapsed else content_container.get_combined_minimum_size().y
		tween.tween_method(_animate_height, custom_minimum_size.y, target_height, 0.3)
	
	func _animate_height(height: float) -> void:
		custom_minimum_size.y = height
	
	func _update_responsive() -> void:
		if responsive_config.is_empty():
			return
		
		# Update panel styling based on screen size
		var style := StyleBoxFlat.new()
		style.bg_color = ui_theme_ref.get_color("surface")
		style.border_width_left = 1
		style.border_width_right = 1
		style.border_width_top = 1
		style.border_width_bottom = 1
		style.border_color = ui_theme_ref.get_color("accent")
		
		var corner_radius := responsive_config.get("padding", 16) / 2
		style.corner_radius_top_left = corner_radius
		style.corner_radius_top_right = corner_radius
		style.corner_radius_bottom_left = corner_radius
		style.corner_radius_bottom_right = corner_radius
		
		add_theme_stylebox_override("panel", style)
	
	func add_content(content: Control) -> void:
		content_container.add_child(content)

class ResponsiveGridContainer extends GridContainer:
	var responsive_config: Dictionary
	var item_size: Vector2
	
	func setup_grid(cols: int, config: Dictionary) -> void:
		columns = cols
		responsive_config = config
		_update_responsive()
	
	func _update_responsive() -> void:
		if responsive_config.is_empty():
			return
		
		# Update spacing between grid items
		add_theme_constant_override("h_separation", responsive_config.get("panel_spacing", 16))
		add_theme_constant_override("v_separation", responsive_config.get("panel_spacing", 16))
		
		# Calculate item size based on available space
		var available_width := get_parent_area_size().x if get_parent() else 800
		var spacing_total := (columns - 1) * responsive_config.get("panel_spacing", 16)
		var margin_total := responsive_config.get("margin", 16) * 2
		
		item_size.x = (available_width - spacing_total - margin_total) / columns
		item_size.y = item_size.x  # Square items for inventory
	
	func add_item(item_data: Dictionary) -> ResponsiveInventoryItem:
		var item := ResponsiveInventoryItem.new()
		item.setup(item_data, item_size, responsive_config)
		add_child(item)
		return item

class ResponsiveInventoryItem extends Control:
	var item_data: Dictionary
	var item_icon: Sprite2D
	var item_count_label: Label
	var hover_panel: Panel
	var responsive_config: Dictionary
	
	signal item_clicked(item_data: Dictionary)
	signal item_hover_start(item_data: Dictionary)
	signal item_hover_end()
	
	func setup(data: Dictionary, size: Vector2, config: Dictionary) -> void:
		item_data = data
		responsive_config = config
		custom_minimum_size = size
		
		_create_item_ui()
		_connect_signals()
	
	func _create_item_ui() -> void:
		# Background
		var bg := Panel.new()
		var bg_style := StyleBoxFlat.new()
		bg_style.bg_color = Color(0.2, 0.2, 0.25, 0.8)
		bg_style.border_width_left = 1
		bg_style.border_width_right = 1
		bg_style.border_width_top = 1
		bg_style.border_width_bottom = 1
		bg_style.border_color = Color(0.5, 0.5, 0.6)
		bg_style.corner_radius_top_left = 4
		bg_style.corner_radius_top_right = 4
		bg_style.corner_radius_bottom_left = 4
		bg_style.corner_radius_bottom_right = 4
		bg.add_theme_stylebox_override("panel", bg_style)
		add_child(bg)
		
		# Item icon
		item_icon = Sprite2D.new()
		item_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		item_icon.position = size / 2
		add_child(item_icon)
		
		# Count label (if item has quantity > 1)
		if item_data.get("count", 1) > 1:
			item_count_label = Label.new()
			item_count_label.text = str(item_data.get("count", 1))
			item_count_label.position = Vector2(size.x - 20, size.y - 16)
			item_count_label.add_theme_color_override("font_color", Color.WHITE)
			add_child(item_count_label)
	
	func _connect_signals() -> void:
		mouse_entered.connect(_on_hover_start)
		mouse_exited.connect(_on_hover_end)
		gui_input.connect(_on_gui_input)
	
	func _on_hover_start() -> void:
		# Scale up slightly on hover
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.1)
		
		item_hover_start.emit(item_data)
	
	func _on_hover_end() -> void:
		# Scale back to normal
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2.ONE, 0.1)
		
		item_hover_end.emit()
	
	func _on_gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			if event.button_index == MOUSE_BUTTON_LEFT:
				item_clicked.emit(item_data)

class ResponsiveHealthBar extends Control:
	var current_hp: int
	var max_hp: int
	var hp_bar: ProgressBar
	var hp_label: Label
	var hp_icon: Sprite2D
	var responsive_config: Dictionary
	var ui_theme_ref: UITheme
	var pixel_art_ref: PixelArtManager
	
	func setup(cur_hp: int, max_hp_val: int, config: Dictionary, theme: UITheme, pixel_art: PixelArtManager) -> void:
		current_hp = cur_hp
		max_hp = max_hp_val
		responsive_config = config
		ui_theme_ref = theme
		pixel_art_ref = pixel_art
		
		_create_health_bar()
		update_health(current_hp, max_hp)
	
	func _create_health_bar() -> void:
		var hbox := HBoxContainer.new()
		add_child(hbox)
		
		# Health icon
		hp_icon = Sprite2D.new()
		var heart_texture := pixel_art_ref.get_sprite("icon_hp")
		if heart_texture:
			hp_icon.texture = heart_texture
			hp_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hbox.add_child(hp_icon)
		
		# Health bar
		hp_bar = ui_theme_ref.create_progress_bar(max_hp, "hp_color")
		hp_bar.custom_minimum_size.x = 200
		hbox.add_child(hp_bar)
		
		# Health text
		hp_label = ui_theme_ref.create_label("100/100", "body", "text_primary")
		hbox.add_child(hp_label)
		
		_update_responsive()
	
	func update_health(new_hp: int, new_max_hp: int = -1) -> void:
		if new_max_hp > 0:
			max_hp = new_max_hp
			hp_bar.max_value = max_hp
		
		var old_hp := current_hp
		current_hp = clamp(new_hp, 0, max_hp)
		
		# Animate health bar change
		var tween := create_tween()
		tween.tween_property(hp_bar, "value", current_hp, 0.3)
		
		# Update text
		hp_label.text = "%d/%d" % [current_hp, max_hp]
		
		# Flash effect if taking damage
		if current_hp < old_hp:
			_flash_damage_effect()
	
	func _flash_damage_effect() -> void:
		var tween := create_tween()
		tween.tween_property(self, "modulate", Color.RED, 0.1)
		tween.tween_property(self, "modulate", Color.WHITE, 0.1)
	
	func _update_responsive() -> void:
		if responsive_config.is_empty():
			return
		
		# Scale health bar based on screen size
		var scale_factor := responsive_config.get("font_scale", 1.0)
		hp_bar.custom_minimum_size.x = 200 * scale_factor
		
		# Update icon size
		var icon_size := responsive_config.get("icon_size", 32)
		if hp_icon:
			hp_icon.scale = Vector2.ONE * (icon_size / 16.0)  # 16 is base icon size

class ResponsiveModal extends PopupPanel:
	var modal_title: String
	var modal_content: String
	var title_label: Label
	var content_label: RichTextLabel
	var button_container: HBoxContainer
	var responsive_config: Dictionary
	var ui_theme_ref: UITheme
	
	signal modal_confirmed()
	signal modal_cancelled()
	
	func setup(title: String, content: String, modal_size: Vector2, config: Dictionary, theme: UITheme) -> void:
		modal_title = title
		modal_content = content
		responsive_config = config
		ui_theme_ref = theme
		
		size = modal_size
		popup_window = false
		
		_create_modal_ui()
		_update_responsive()
	
	func _create_modal_ui() -> void:
		var main_vbox := VBoxContainer.new()
		add_child(main_vbox)
		
		# Title
		title_label = ui_theme_ref.create_label(modal_title, "heading", "accent")
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		main_vbox.add_child(title_label)
		
		var separator := HSeparator.new()
		main_vbox.add_child(separator)
		
		# Content
		content_label = ui_theme_ref.create_rich_label(modal_content)
		content_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		main_vbox.add_child(content_label)
		
		# Buttons
		button_container = HBoxContainer.new()
		button_container.alignment = BoxContainer.ALIGNMENT_CENTER
		main_vbox.add_child(button_container)
		
		var confirm_btn := ui_theme_ref.create_animated_button("OK", "medium")
		confirm_btn.pressed.connect(_on_confirm)
		button_container.add_child(confirm_btn)
		
		var cancel_btn := ui_theme_ref.create_animated_button("Cancel", "medium")
		cancel_btn.pressed.connect(_on_cancel)
		button_container.add_child(cancel_btn)
	
	func _on_confirm() -> void:
		modal_confirmed.emit()
		hide()
	
	func _on_cancel() -> void:
		modal_cancelled.emit()
		hide()
	
	func _update_responsive() -> void:
		if responsive_config.is_empty():
			return
		
		# Update modal styling
		var style := StyleBoxFlat.new()
		style.bg_color = ui_theme_ref.get_color("surface")
		style.border_width_left = 3
		style.border_width_right = 3
		style.border_width_top = 3
		style.border_width_bottom = 3
		style.border_color = ui_theme_ref.get_color("accent")
		
		var corner_radius := responsive_config.get("padding", 20)
		style.corner_radius_top_left = corner_radius
		style.corner_radius_top_right = corner_radius
		style.corner_radius_bottom_left = corner_radius
		style.corner_radius_bottom_right = corner_radius
		
		add_theme_stylebox_override("panel", style)

class ResponsiveNotification extends Panel:
	var notification_title: String
	var notification_message: String
	var notification_type: String
	var title_label: Label
	var message_label: Label
	var close_button: Button
	var auto_hide_timer: Timer
	var responsive_config: Dictionary
	var ui_theme_ref: UITheme
	
	signal notification_closed()
	
	func setup(title: String, message: String, type: String, config: Dictionary, theme: UITheme) -> void:
		notification_title = title
		notification_message = message
		notification_type = type
		responsive_config = config
		ui_theme_ref = theme
		
		_create_notification_ui()
		_setup_auto_hide()
		_update_responsive()
	
	func _create_notification_ui() -> void:
		var hbox := HBoxContainer.new()
		add_child(hbox)
		
		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(vbox)
		
		# Title
		title_label = ui_theme_ref.create_label(notification_title, "heading", "text_primary")
		vbox.add_child(title_label)
		
		# Message
		message_label = ui_theme_ref.create_label(notification_message, "body", "text_secondary")
		message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(message_label)
		
		# Close button
		close_button = ui_theme_ref.create_button("×", "small", "secondary")
		close_button.pressed.connect(_on_close)
		hbox.add_child(close_button)
	
	func _setup_auto_hide() -> void:
		auto_hide_timer = Timer.new()
		auto_hide_timer.wait_time = 5.0
		auto_hide_timer.one_shot = true
		auto_hide_timer.timeout.connect(_auto_hide)
		add_child(auto_hide_timer)
		auto_hide_timer.start()
	
	func _auto_hide() -> void:
		_fade_out()
	
	func _on_close() -> void:
		_fade_out()
	
	func _fade_out() -> void:
		var tween := create_tween()
		tween.tween_property(self, "modulate:a", 0.0, 0.3)
		tween.finished.connect(_on_fade_complete)
	
	func _on_fade_complete() -> void:
		notification_closed.emit()
		queue_free()
	
	func _update_responsive() -> void:
		if responsive_config.is_empty():
			return
		
		# Style based on notification type
		var style := StyleBoxFlat.new()
		match notification_type:
			"success":
				style.bg_color = ui_theme_ref.get_color("success")
			"warning":
				style.bg_color = ui_theme_ref.get_color("warning")
			"error":
				style.bg_color = ui_theme_ref.get_color("error")
			_:
				style.bg_color = ui_theme_ref.get_color("primary")
		
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8
		
		add_theme_stylebox_override("panel", style)

class ResponsiveHUD extends Control:
	var health_bar: ResponsiveHealthBar
	var mana_bar: ResponsiveHealthBar
	var xp_bar: ProgressBar
	var gold_label: Label
	var level_label: Label
	var message_log: RichTextLabel
	var inventory_button: Button
	var menu_button: Button
	var responsive_config: Dictionary
	var ui_theme_ref: UITheme
	var pixel_art_ref: PixelArtManager
	
	signal inventory_requested()
	signal menu_requested()
	
	func setup(config: Dictionary, theme: UITheme, pixel_art: PixelArtManager) -> void:
		responsive_config = config
		ui_theme_ref = theme
		pixel_art_ref = pixel_art
		
		_create_hud_layout()
		_update_responsive()
	
	func _create_hud_layout() -> void:
		# Main HUD container
		var main_container := Control.new()
		main_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(main_container)
		
		# Top bar (health, mana, level, gold)
		var top_bar := HBoxContainer.new()
		top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		top_bar.position.y = responsive_config.get("margin", 16)
		main_container.add_child(top_bar)
		
		# Health bar
		health_bar = ResponsiveHealthBar.new()
		health_bar.setup(100, 100, responsive_config, ui_theme_ref, pixel_art_ref)
		top_bar.add_child(health_bar)
		
		top_bar.add_child(Control.new())  # Spacer
		
		# Level and XP
		var level_container := VBoxContainer.new()
		top_bar.add_child(level_container)
		
		level_label = ui_theme_ref.create_label("Level 1", "body", "text_primary")
		level_container.add_child(level_label)
		
		xp_bar = ui_theme_ref.create_progress_bar(100, "xp_color")
		xp_bar.custom_minimum_size.x = 150
		level_container.add_child(xp_bar)
		
		top_bar.add_child(Control.new())  # Spacer
		
		# Gold
		var gold_container := HBoxContainer.new()
		top_bar.add_child(gold_container)
		
		var gold_icon := Sprite2D.new()
		var gold_texture := pixel_art_ref.get_sprite("icon_gold")
		if gold_texture:
			gold_icon.texture = gold_texture
			gold_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gold_container.add_child(gold_icon)
		
		gold_label = ui_theme_ref.create_label("0", "body", "text_primary")
		gold_container.add_child(gold_label)
		
		# Bottom bar (action buttons)
		var bottom_bar := HBoxContainer.new()
		bottom_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		bottom_bar.position.y -= responsive_config.get("margin", 16) + responsive_config.get("button_height", 40)
		main_container.add_child(bottom_bar)
		
		inventory_button = ui_theme_ref.create_animated_button("Inventory", "large")
		inventory_button.pressed.connect(_on_inventory_requested)
		bottom_bar.add_child(inventory_button)
		
		bottom_bar.add_child(Control.new())  # Spacer
		
		menu_button = ui_theme_ref.create_animated_button("Menu", "medium")
		menu_button.pressed.connect(_on_menu_requested)
		bottom_bar.add_child(menu_button)
		
		# Message log (side panel)
		var log_panel := ui_theme_ref.create_panel()
		log_panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
		log_panel.custom_minimum_size.x = 300
		log_panel.position.x -= 320
		main_container.add_child(log_panel)
		
		message_log = ui_theme_ref.create_rich_label()
		message_log.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		message_log.custom_minimum_size.x = 280
		log_panel.add_child(message_log)
	
	func _on_inventory_requested() -> void:
		inventory_requested.emit()
	
	func _on_menu_requested() -> void:
		menu_requested.emit()
	
	func update_health(current_hp: int, max_hp: int) -> void:
		if health_bar:
			health_bar.update_health(current_hp, max_hp)
	
	func update_level(level: int, current_xp: int, xp_to_next: int) -> void:
		if level_label:
			level_label.text = "Level %d" % level
		if xp_bar:
			xp_bar.max_value = xp_to_next
			xp_bar.value = current_xp
	
	func update_gold(amount: int) -> void:
		if gold_label:
			gold_label.text = str(amount)
	
	func add_message(message: String, color: Color = Color.WHITE) -> void:
		if message_log:
			var color_tag := "[color=#%s]" % color.to_html()
			message_log.text += color_tag + message + "[/color]\n"
			
			# Auto-scroll to bottom
			call_deferred("_scroll_to_bottom")
	
	func _scroll_to_bottom() -> void:
		if message_log:
			message_log.scroll_to_line(message_log.get_line_count() - 1)
	
	func _update_responsive() -> void:
		if responsive_config.is_empty():
			return
		
		# Update component sizes based on screen size
		var scale_factor := responsive_config.get("font_scale", 1.0)
		
		# Update all child components
		for child in get_children():
			if child.has_method("_update_responsive"):
				child._update_responsive()