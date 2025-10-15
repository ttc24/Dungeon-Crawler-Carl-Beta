extends Node
class_name VisualEffects

## Visual effects system for combat feedback and polish

signal effect_completed(effect_name: String)

static func create_damage_number(position: Vector2, damage: int, is_critical: bool = false, is_healing: bool = false) -> Node:
	var damage_label := Label.new()
	damage_label.position = position
	damage_label.text = str(damage)
	damage_label.z_index = 100
	
	# Set color based on damage type
	if is_healing:
		damage_label.modulate = Color.GREEN
		damage_label.text = "+" + damage_label.text
	elif is_critical:
		damage_label.modulate = Color.ORANGE
		damage_label.text += "!"
	else:
		damage_label.modulate = Color.RED
	
	# Create floating animation
	var tween := create_tween()
	tween.set_parallel(true)
	
	# Float upward
	tween.tween_property(damage_label, "position", position + Vector2(0, -50), 1.0)
	
	# Fade out
	tween.tween_property(damage_label, "modulate:a", 0.0, 1.0)
	
	# Scale effect for critical hits
	if is_critical:
		damage_label.scale = Vector2(1.5, 1.5)
		tween.tween_property(damage_label, "scale", Vector2(1.0, 1.0), 0.3)
	
	# Remove after animation
	tween.tween_callback(damage_label.queue_free).set_delay(1.0)
	
	return damage_label

static func create_status_effect_icon(position: Vector2, effect_name: String, duration: float) -> Node:
	var icon := ColorRect.new()
	icon.size = Vector2(20, 20)
	icon.position = position + Vector2(0, -30)
	icon.z_index = 90
	
	# Set color based on effect type
	match effect_name:
		"poison":
			icon.color = Color.GREEN
		"burn":
			icon.color = Color.RED
		"frozen":
			icon.color = Color.CYAN
		"slowed":
			icon.color = Color.BLUE
		_:
			icon.color = Color.GRAY
	
	# Pulsing animation
	var tween := create_tween()
	tween.set_loops()
	tween.tween_property(icon, "modulate:a", 0.5, 0.5)
	tween.tween_property(icon, "modulate:a", 1.0, 0.5)
	
	# Remove after duration
	get_tree().create_timer(duration).timeout.connect(icon.queue_free)
	
	return icon

static func create_screen_shake(camera: Camera2D, intensity: float, duration: float) -> void:
	if not camera:
		return
	
	var original_position := camera.position
	var tween := create_tween()
	
	for i in range(int(duration * 60)): # 60 FPS
		var shake_offset := Vector2(
			randf_range(-intensity, intensity),
			randf_range(-intensity, intensity)
		)
		tween.tween_property(camera, "position", original_position + shake_offset, 1.0/60.0)
	
	# Return to original position
	tween.tween_property(camera, "position", original_position, 0.1)

static func create_flash_effect(node: Node, color: Color, duration: float) -> void:
	if not node.has_method("set_modulate"):
		return
	
	var original_modulate = node.modulate
	var tween := create_tween()
	
	# Flash to color
	tween.tween_property(node, "modulate", color, duration * 0.2)
	# Flash back to original
	tween.tween_property(node, "modulate", original_modulate, duration * 0.8)

static func create_level_up_effect(position: Vector2) -> Node:
	var effect_container := Node2D.new()
	effect_container.position = position
	effect_container.z_index = 110
	
	# Create multiple particles for level up
	for i in range(8):
		var particle := ColorRect.new()
		particle.size = Vector2(4, 4)
		particle.color = Color.GOLD
		particle.position = Vector2.ZERO
		effect_container.add_child(particle)
		
		var angle := (i / 8.0) * TAU
		var target_pos := Vector2(cos(angle), sin(angle)) * 40
		
		var tween := create_tween()
		tween.set_parallel(true)
		
		# Spread outward
		tween.tween_property(particle, "position", target_pos, 1.0)
		# Fade out
		tween.tween_property(particle, "modulate:a", 0.0, 1.0)
		# Scale up then down
		tween.tween_property(particle, "scale", Vector2(2.0, 2.0), 0.5)
		tween.tween_property(particle, "scale", Vector2(0.1, 0.1), 0.5).set_delay(0.5)
	
	# Level up text
	var level_text := Label.new()
	level_text.text = "LEVEL UP!"
	level_text.position = Vector2(-40, -60)
	level_text.modulate = Color.GOLD
	level_text.z_index = 111
	effect_container.add_child(level_text)
	
	var text_tween := create_tween()
	text_tween.set_parallel(true)
	
	# Scale effect on text
	level_text.scale = Vector2(2.0, 2.0)
	text_tween.tween_property(level_text, "scale", Vector2(1.0, 1.0), 0.5)
	
	# Float up and fade
	text_tween.tween_property(level_text, "position", level_text.position + Vector2(0, -30), 2.0)
	text_tween.tween_property(level_text, "modulate:a", 0.0, 2.0)
	
	# Clean up
	get_tree().create_timer(2.5).timeout.connect(effect_container.queue_free)
	
	return effect_container

static func create_item_pickup_effect(position: Vector2, item_name: String) -> Node:
	var pickup_label := Label.new()
	pickup_label.text = "+" + item_name
	pickup_label.position = position + Vector2(-20, -10)
	pickup_label.modulate = Color.CYAN
	pickup_label.z_index = 100
	
	var tween := create_tween()
	tween.set_parallel(true)
	
	# Float up
	tween.tween_property(pickup_label, "position", pickup_label.position + Vector2(0, -40), 1.5)
	# Fade out
	tween.tween_property(pickup_label, "modulate:a", 0.0, 1.5)
	
	# Clean up
	tween.tween_callback(pickup_label.queue_free).set_delay(1.5)
	
	return pickup_label

static func create_spell_effect(position: Vector2, spell_type: String) -> Node:
	var effect_node := Node2D.new()
	effect_node.position = position
	effect_node.z_index = 95
	
	match spell_type:
		"fire":
			_create_fire_effect(effect_node)
		"ice":
			_create_ice_effect(effect_node)
		"lightning":
			_create_lightning_effect(effect_node)
		"poison":
			_create_poison_effect(effect_node)
		_:
			_create_generic_spell_effect(effect_node)
	
	# Auto cleanup after 2 seconds
	get_tree().create_timer(2.0).timeout.connect(effect_node.queue_free)
	
	return effect_node

static func _create_fire_effect(parent: Node2D) -> void:
	for i in range(6):
		var flame := ColorRect.new()
		flame.size = Vector2(8, 12)
		flame.color = Color.RED if i % 2 == 0 else Color.ORANGE
		flame.position = Vector2(randf_range(-10, 10), randf_range(-10, 10))
		parent.add_child(flame)
		
		var tween := create_tween()
		tween.set_parallel(true)
		
		# Flicker effect
		tween.tween_property(flame, "modulate:a", 0.3, 0.2)
		tween.tween_property(flame, "modulate:a", 1.0, 0.2).set_delay(0.2)
		tween.set_loops(5)
		
		# Fade out
		tween.tween_property(flame, "modulate:a", 0.0, 0.5).set_delay(1.5)

static func _create_ice_effect(parent: Node2D) -> void:
	for i in range(4):
		var ice_shard := ColorRect.new()
		ice_shard.size = Vector2(6, 16)
		ice_shard.color = Color.CYAN
		ice_shard.position = Vector2(randf_range(-15, 15), randf_range(-15, 15))
		ice_shard.rotation = randf_range(0, TAU)
		parent.add_child(ice_shard)
		
		var tween := create_tween()
		tween.set_parallel(true)
		
		# Spin
		tween.tween_property(ice_shard, "rotation", ice_shard.rotation + TAU, 1.0)
		# Scale down
		tween.tween_property(ice_shard, "scale", Vector2(0.1, 0.1), 1.0)
		# Fade out
		tween.tween_property(ice_shard, "modulate:a", 0.0, 1.0)

static func _create_lightning_effect(parent: Node2D) -> void:
	var lightning := Line2D.new()
	lightning.width = 3.0
	lightning.default_color = Color.YELLOW
	
	# Create jagged lightning bolt
	var points := PackedVector2Array()
	points.append(Vector2(0, -20))
	for i in range(5):
		var x := randf_range(-10, 10)
		var y := -20 + (i + 1) * 8
		points.append(Vector2(x, y))
	points.append(Vector2(0, 20))
	
	lightning.points = points
	parent.add_child(lightning)
	
	# Flash effect
	var tween := create_tween()
	for i in range(3):
		tween.tween_property(lightning, "modulate:a", 0.0, 0.1)
		tween.tween_property(lightning, "modulate:a", 1.0, 0.1)
	tween.tween_property(lightning, "modulate:a", 0.0, 0.3)

static func _create_poison_effect(parent: Node2D) -> void:
	for i in range(8):
		var bubble := ColorRect.new()
		bubble.size = Vector2(6, 6)
		bubble.color = Color.GREEN
		bubble.position = Vector2(randf_range(-20, 20), 20)
		parent.add_child(bubble)
		
		var tween := create_tween()
		tween.set_parallel(true)
		
		# Float upward
		tween.tween_property(bubble, "position", bubble.position + Vector2(randf_range(-5, 5), -40), 2.0)
		# Fade out
		tween.tween_property(bubble, "modulate:a", 0.0, 2.0)
		# Scale variation
		var scale_factor := randf_range(0.5, 1.5)
		tween.tween_property(bubble, "scale", Vector2(scale_factor, scale_factor), 1.0)

static func _create_generic_spell_effect(parent: Node2D) -> void:
	var sparkle := ColorRect.new()
	sparkle.size = Vector2(16, 16)
	sparkle.color = Color.WHITE
	sparkle.position = Vector2(-8, -8)
	parent.add_child(sparkle)
	
	var tween := create_tween()
	tween.set_parallel(true)
	
	# Pulse
	tween.tween_property(sparkle, "scale", Vector2(2.0, 2.0), 0.5)
	tween.tween_property(sparkle, "scale", Vector2(0.1, 0.1), 0.5).set_delay(0.5)
	# Fade
	tween.tween_property(sparkle, "modulate:a", 0.0, 1.0)

static func create_tween() -> Tween:
	if Engine.get_main_loop():
		return Engine.get_main_loop().create_tween()
	else:
		# Fallback for when there's no scene tree
		return Tween.new()

static func get_tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree