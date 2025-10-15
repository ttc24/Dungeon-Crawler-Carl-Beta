extends Resource
class_name UITheme

## Enhanced UI Theme System for Dungeon Crawler Carl
## Provides consistent styling, animations, and visual effects

signal theme_changed(theme_name: String)

enum ThemeType {
	CLASSIC,
	DARK,
	GOLDEN,
	NIGHTMARE,
	PIXEL_RETRO
}

var current_theme: ThemeType = ThemeType.CLASSIC

# Color Palettes
var color_palettes := {
	ThemeType.CLASSIC: {
		"primary": Color(0.2, 0.3, 0.5),
		"secondary": Color(0.4, 0.5, 0.7),
		"accent": Color(0.8, 0.6, 0.2),
		"background": Color(0.1, 0.1, 0.15),
		"surface": Color(0.15, 0.15, 0.2),
		"text_primary": Color(0.9, 0.9, 0.9),
		"text_secondary": Color(0.7, 0.7, 0.7),
		"success": Color(0.3, 0.8, 0.3),
		"warning": Color(0.9, 0.7, 0.2),
		"error": Color(0.8, 0.3, 0.3),
		"hp_color": Color(0.8, 0.2, 0.2),
		"mana_color": Color(0.2, 0.4, 0.8),
		"xp_color": Color(0.6, 0.8, 0.3)
	},
	
	ThemeType.DARK: {
		"primary": Color(0.15, 0.15, 0.15),
		"secondary": Color(0.25, 0.25, 0.25),
		"accent": Color(0.7, 0.3, 0.7),
		"background": Color(0.05, 0.05, 0.05),
		"surface": Color(0.1, 0.1, 0.1),
		"text_primary": Color(0.95, 0.95, 0.95),
		"text_secondary": Color(0.8, 0.8, 0.8),
		"success": Color(0.2, 0.7, 0.2),
		"warning": Color(0.8, 0.6, 0.1),
		"error": Color(0.7, 0.2, 0.2),
		"hp_color": Color(0.9, 0.1, 0.1),
		"mana_color": Color(0.1, 0.3, 0.9),
		"xp_color": Color(0.5, 0.9, 0.2)
	},
	
	ThemeType.GOLDEN: {
		"primary": Color(0.8, 0.6, 0.2),
		"secondary": Color(0.6, 0.4, 0.1),
		"accent": Color(1.0, 0.8, 0.3),
		"background": Color(0.1, 0.08, 0.05),
		"surface": Color(0.15, 0.12, 0.08),
		"text_primary": Color(1.0, 0.9, 0.7),
		"text_secondary": Color(0.8, 0.7, 0.5),
		"success": Color(0.4, 0.8, 0.2),
		"warning": Color(1.0, 0.6, 0.0),
		"error": Color(0.8, 0.2, 0.1),
		"hp_color": Color(0.9, 0.3, 0.1),
		"mana_color": Color(0.2, 0.5, 0.9),
		"xp_color": Color(0.8, 0.8, 0.2)
	},
	
	ThemeType.NIGHTMARE: {
		"primary": Color(0.3, 0.1, 0.1),
		"secondary": Color(0.2, 0.05, 0.05),
		"accent": Color(0.8, 0.1, 0.1),
		"background": Color(0.05, 0.0, 0.0),
		"surface": Color(0.1, 0.02, 0.02),
		"text_primary": Color(0.9, 0.7, 0.7),
		"text_secondary": Color(0.7, 0.5, 0.5),
		"success": Color(0.5, 0.2, 0.2),
		"warning": Color(0.8, 0.4, 0.1),
		"error": Color(1.0, 0.2, 0.2),
		"hp_color": Color(1.0, 0.0, 0.0),
		"mana_color": Color(0.3, 0.1, 0.5),
		"xp_color": Color(0.6, 0.1, 0.1)
	},
	
	ThemeType.PIXEL_RETRO: {
		"primary": Color(0.2, 0.6, 0.2),
		"secondary": Color(0.1, 0.4, 0.1),
		"accent": Color(0.4, 0.8, 0.4),
		"background": Color(0.0, 0.1, 0.0),
		"surface": Color(0.05, 0.15, 0.05),
		"text_primary": Color(0.8, 1.0, 0.8),
		"text_secondary": Color(0.6, 0.8, 0.6),
		"success": Color(0.2, 1.0, 0.2),
		"warning": Color(1.0, 1.0, 0.2),
		"error": Color(1.0, 0.2, 0.2),
		"hp_color": Color(1.0, 0.3, 0.3),
		"mana_color": Color(0.3, 0.3, 1.0),
		"xp_color": Color(0.3, 1.0, 0.3)
	}
}

# Font configurations
var font_configs := {
	"title": {"size": 24, "weight": "bold"},
	"heading": {"size": 18, "weight": "bold"},
	"body": {"size": 14, "weight": "normal"},
	"small": {"size": 12, "weight": "normal"},
	"tiny": {"size": 10, "weight": "normal"},
	"ui": {"size": 16, "weight": "normal"}
}

# Animation configurations
var animation_configs := {
	"fast": 0.1,
	"normal": 0.2,
	"slow": 0.3,
	"very_slow": 0.5
}

# Spacing and sizing
var spacing := {
	"tiny": 4,
	"small": 8,
	"medium": 16,
	"large": 24,
	"huge": 32
}

var button_sizes := {
	"small": Vector2(80, 32),
	"medium": Vector2(120, 40),
	"large": Vector2(160, 48),
	"huge": Vector2(200, 56)
}

func get_color(color_name: String) -> Color:
	var palette = color_palettes.get(current_theme, color_palettes[ThemeType.CLASSIC])
	return palette.get(color_name, Color.WHITE)

func set_theme(theme: ThemeType) -> void:
	current_theme = theme
	theme_changed.emit(get_theme_name(theme))

func get_theme_name(theme: ThemeType) -> String:
	match theme:
		ThemeType.CLASSIC: return "Classic"
		ThemeType.DARK: return "Dark"
		ThemeType.GOLDEN: return "Golden"
		ThemeType.NIGHTMARE: return "Nightmare"
		ThemeType.PIXEL_RETRO: return "Pixel Retro"
		_: return "Unknown"

# Create styled button
func create_button(text: String, size: String = "medium", style: String = "primary") -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = button_sizes.get(size, button_sizes["medium"])
	
	# Create custom style
	var style_normal := StyleBoxFlat.new()
	var style_hover := StyleBoxFlat.new()
	var style_pressed := StyleBoxFlat.new()
	
	match style:
		"primary":
			style_normal.bg_color = get_color("primary")
			style_hover.bg_color = get_color("primary").lightened(0.2)
			style_pressed.bg_color = get_color("primary").darkened(0.2)
		"secondary":
			style_normal.bg_color = get_color("secondary")
			style_hover.bg_color = get_color("secondary").lightened(0.2)
			style_pressed.bg_color = get_color("secondary").darkened(0.2)
		"accent":
			style_normal.bg_color = get_color("accent")
			style_hover.bg_color = get_color("accent").lightened(0.2)
			style_pressed.bg_color = get_color("accent").darkened(0.2)
	
	# Configure style properties
	for style_box in [style_normal, style_hover, style_pressed]:
		style_box.border_width_left = 2
		style_box.border_width_right = 2
		style_box.border_width_top = 2
		style_box.border_width_bottom = 2
		style_box.border_color = get_color("accent")
		style_box.corner_radius_top_left = 4
		style_box.corner_radius_top_right = 4
		style_box.corner_radius_bottom_left = 4
		style_box.corner_radius_bottom_right = 4
	
	button.add_theme_stylebox_override("normal", style_normal)
	button.add_theme_stylebox_override("hover", style_hover)
	button.add_theme_stylebox_override("pressed", style_pressed)
	button.add_theme_color_override("font_color", get_color("text_primary"))
	
	return button

# Create styled panel
func create_panel(with_border: bool = true) -> Panel:
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	
	style.bg_color = get_color("surface")
	
	if with_border:
		style.border_width_left = 1
		style.border_width_right = 1
		style.border_width_top = 1
		style.border_width_bottom = 1
		style.border_color = get_color("accent")
	
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	
	panel.add_theme_stylebox_override("panel", style)
	
	return panel

# Create styled label
func create_label(text: String, font_type: String = "body", color_name: String = "text_primary") -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", get_color(color_name))
	
	# TODO: Add font size configuration when custom fonts are available
	
	return label

# Create styled rich text label
func create_rich_label(text: String = "") -> RichTextLabel:
	var label := RichTextLabel.new()
	label.text = text
	label.fit_content = true
	label.add_theme_color_override("default_color", get_color("text_primary"))
	label.add_theme_color_override("font_selected_color", get_color("accent"))
	
	return label

# Create progress bar with custom styling
func create_progress_bar(max_value: float = 100.0, color_name: String = "success") -> ProgressBar:
	var progress_bar := ProgressBar.new()
	progress_bar.max_value = max_value
	progress_bar.custom_minimum_size.y = 20
	
	# Background style
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = get_color("background")
	bg_style.border_width_left = 1
	bg_style.border_width_right = 1
	bg_style.border_width_top = 1
	bg_style.border_width_bottom = 1
	bg_style.border_color = get_color("secondary")
	bg_style.corner_radius_top_left = 3
	bg_style.corner_radius_top_right = 3
	bg_style.corner_radius_bottom_left = 3
	bg_style.corner_radius_bottom_right = 3
	
	# Foreground style
	var fg_style := StyleBoxFlat.new()
	fg_style.bg_color = get_color(color_name)
	fg_style.corner_radius_top_left = 2
	fg_style.corner_radius_top_right = 2
	fg_style.corner_radius_bottom_left = 2
	fg_style.corner_radius_bottom_right = 2
	
	progress_bar.add_theme_stylebox_override("background", bg_style)
	progress_bar.add_theme_stylebox_override("fill", fg_style)
	
	return progress_bar

# Create animated button with hover effects
func create_animated_button(text: String, size: String = "medium") -> Button:
	var button := create_button(text, size, "primary")
	
	# Add hover animation
	button.mouse_entered.connect(_on_button_hover.bind(button, true))
	button.mouse_exited.connect(_on_button_hover.bind(button, false))
	
	return button

func _on_button_hover(button: Button, is_hovering: bool) -> void:
	var tween := create_tween()
	var target_scale := Vector2(1.05, 1.05) if is_hovering else Vector2.ONE
	
	tween.tween_property(button, "scale", target_scale, animation_configs["fast"])
	
	# Add subtle rotation for extra flair
	var target_rotation := 0.02 if is_hovering else 0.0
	tween.parallel().tween_property(button, "rotation", target_rotation, animation_configs["fast"])

# Create notification popup
func create_notification(title: String, message: String, type: String = "info", duration: float = 3.0) -> Control:
	var notification := Panel.new()
	notification.custom_minimum_size = Vector2(300, 80)
	
	var bg_style := StyleBoxFlat.new()
	match type:
		"success":
			bg_style.bg_color = get_color("success")
		"warning":
			bg_style.bg_color = get_color("warning")
		"error":
			bg_style.bg_color = get_color("error")
		_:
			bg_style.bg_color = get_color("primary")
	
	bg_style.corner_radius_top_left = 8
	bg_style.corner_radius_top_right = 8
	bg_style.corner_radius_bottom_left = 8
	bg_style.corner_radius_bottom_right = 8
	bg_style.border_width_left = 2
	bg_style.border_width_right = 2
	bg_style.border_width_top = 2
	bg_style.border_width_bottom = 2
	bg_style.border_color = get_color("accent")
	
	notification.add_theme_stylebox_override("panel", bg_style)
	
	var vbox := VBoxContainer.new()
	notification.add_child(vbox)
	
	var title_label := create_label(title, "heading", "text_primary")
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_label)
	
	var message_label := create_label(message, "body", "text_secondary")
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(message_label)
	
	# Auto-remove after duration
	var timer := Timer.new()
	timer.wait_time = duration
	timer.one_shot = true
	timer.timeout.connect(notification.queue_free)
	notification.add_child(timer)
	timer.start()
	
	# Fade in animation
	notification.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(notification, "modulate:a", 1.0, animation_configs["normal"])
	
	# Fade out animation before removal
	var fade_timer := Timer.new()
	fade_timer.wait_time = duration - 0.5
	fade_timer.one_shot = true
	fade_timer.timeout.connect(_fade_out_notification.bind(notification))
	notification.add_child(fade_timer)
	fade_timer.start()
	
	return notification

func _fade_out_notification(notification: Control) -> void:
	var tween := create_tween()
	tween.tween_property(notification, "modulate:a", 0.0, animation_configs["normal"])

# Create modal dialog
func create_modal_dialog(title: String, content: String = "", size: Vector2 = Vector2(400, 300)) -> AcceptDialog:
	var dialog := AcceptDialog.new()
	dialog.title = title
	dialog.size = size
	
	# Custom styling for dialog
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = get_color("surface")
	bg_style.border_width_left = 3
	bg_style.border_width_right = 3
	bg_style.border_width_top = 3
	bg_style.border_width_bottom = 3
	bg_style.border_color = get_color("accent")
	bg_style.corner_radius_top_left = 10
	bg_style.corner_radius_top_right = 10
	bg_style.corner_radius_bottom_left = 10
	bg_style.corner_radius_bottom_right = 10
	
	# Add content if provided
	if content != "":
		var content_label := create_rich_label(content)
		content_label.custom_minimum_size = Vector2(size.x - 40, size.y - 100)
		dialog.add_child(content_label)
	
	return dialog

# Create card-style container
func create_card(title: String = "", with_shadow: bool = true) -> Panel:
	var card := Panel.new()
	
	var style := StyleBoxFlat.new()
	style.bg_color = get_color("surface")
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_color = get_color("primary")
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	
	if with_shadow:
		style.shadow_color = Color(0, 0, 0, 0.3)
		style.shadow_size = 4
		style.shadow_offset = Vector2(2, 2)
	
	card.add_theme_stylebox_override("panel", style)
	
	if title != "":
		var vbox := VBoxContainer.new()
		card.add_child(vbox)
		
		var title_label := create_label(title, "heading", "accent")
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(title_label)
		
		var separator := HSeparator.new()
		vbox.add_child(separator)
	
	return card

# Create tooltip
func create_tooltip(target: Control, text: String) -> void:
	var tooltip := create_label(text, "small", "text_primary")
	tooltip.add_theme_stylebox_override("normal", create_panel().get_theme_stylebox("panel"))
	tooltip.visible = false
	
	target.mouse_entered.connect(_show_tooltip.bind(tooltip, target))
	target.mouse_exited.connect(_hide_tooltip.bind(tooltip))
	
	target.add_child(tooltip)

func _show_tooltip(tooltip: Label, target: Control) -> void:
	tooltip.visible = true
	tooltip.position = target.get_global_mouse_position() + Vector2(10, 10)

func _hide_tooltip(tooltip: Label) -> void:
	tooltip.visible = false

# Animate UI element entrance
func animate_entrance(element: Control, animation_type: String = "slide_up") -> void:
	match animation_type:
		"slide_up":
			element.position.y += 50
			element.modulate.a = 0.0
			var tween := create_tween()
			tween.parallel().tween_property(element, "position:y", element.position.y - 50, animation_configs["normal"])
			tween.parallel().tween_property(element, "modulate:a", 1.0, animation_configs["normal"])
		
		"fade_in":
			element.modulate.a = 0.0
			var tween := create_tween()
			tween.tween_property(element, "modulate:a", 1.0, animation_configs["normal"])
		
		"scale_in":
			element.scale = Vector2.ZERO
			var tween := create_tween()
			tween.tween_property(element, "scale", Vector2.ONE, animation_configs["normal"])
			tween.tween_method(_bounce_scale, 1.0, 1.0, animation_configs["fast"])

func _bounce_scale(value: float) -> void:
	# Add a subtle bounce effect
	pass

# Create tween helper
func create_tween() -> Tween:
	# This would need to be called from a Node context
	# For now, return a new Tween (Node classes would override this)
	return Tween.new()

# Theme presets for different game modes
func apply_game_mode_theme(mode: String) -> void:
	match mode:
		"tourist":
			set_theme(ThemeType.CLASSIC)
		"normal":
			set_theme(ThemeType.CLASSIC)
		"hard":
			set_theme(ThemeType.DARK)
		"nightmare":
			set_theme(ThemeType.NIGHTMARE)
		"apocalypse":
			set_theme(ThemeType.NIGHTMARE)
		"new_game_plus":
			set_theme(ThemeType.GOLDEN)
		"daily_challenge":
			set_theme(ThemeType.PIXEL_RETRO)
		_:
			set_theme(ThemeType.CLASSIC)