extends Node
class_name PixelArtManager

## Pixel Art Asset Manager for Dungeon Crawler Carl
## Manages creation, loading, and rendering of all pixel art assets

signal asset_loaded(asset_name: String, texture: Texture2D)
signal sprite_animation_complete(sprite_name: String, animation: String)

# Sprite categories
enum SpriteType {
	CHARACTER,
	ENEMY,
	BOSS,
	ITEM,
	ENVIRONMENT,
	UI,
	EFFECT,
	TRAP
}

enum AnimationState {
	IDLE,
	WALKING,
	ATTACKING,
	HURT,
	DEATH,
	SPECIAL
}

# Asset storage
var loaded_textures: Dictionary = {}
var sprite_sheets: Dictionary = {}
var animation_data: Dictionary = {}

# Pixel art specifications
const TILE_SIZE := 16
const CHARACTER_SIZE := Vector2(16, 24)
const UI_ICON_SIZE := Vector2(16, 16)
const EFFECT_SIZE := Vector2(32, 32)

# Color palettes for consistent art style
var color_palettes := {
	"dungeon": {
		"wall": Color(0.3, 0.2, 0.15),
		"floor": Color(0.4, 0.35, 0.25),
		"door": Color(0.6, 0.4, 0.2),
		"accent": Color(0.8, 0.6, 0.3)
	},
	
	"character": {
		"skin": Color(0.9, 0.7, 0.6),
		"hair": Color(0.4, 0.2, 0.1),
		"clothes": Color(0.2, 0.3, 0.6),
		"metal": Color(0.7, 0.7, 0.8)
	},
	
	"ui": {
		"background": Color(0.1, 0.1, 0.15),
		"panel": Color(0.15, 0.15, 0.2),
		"border": Color(0.8, 0.6, 0.2),
		"text": Color(0.9, 0.9, 0.9)
	},
	
	"effects": {
		"fire": Color(1.0, 0.5, 0.1),
		"ice": Color(0.6, 0.8, 1.0),
		"poison": Color(0.5, 0.8, 0.2),
		"magic": Color(0.8, 0.3, 0.8)
	}
}

func _ready() -> void:
	create_default_sprites()
	setup_animations()

# Create default pixel art sprites
func create_default_sprites() -> void:
	print("Creating default pixel art sprites...")
	
	# Create player character sprites
	create_character_sprites()
	
	# Create enemy sprites
	create_enemy_sprites()
	
	# Create boss sprites
	create_boss_sprites()
	
	# Create item sprites
	create_item_sprites()
	
	# Create environment sprites
	create_environment_sprites()
	
	# Create UI sprites
	create_ui_sprites()
	
	# Create effect sprites
	create_effect_sprites()
	
	print("Default sprites created successfully!")

func create_character_sprites() -> void:
	# Player character - Carl
	var carl_idle := create_player_sprite("idle")
	var carl_walk := create_player_sprite("walking")
	var carl_attack := create_player_sprite("attacking")
	var carl_hurt := create_player_sprite("hurt")
	
	sprite_sheets["player"] = {
		"idle": carl_idle,
		"walking": carl_walk,
		"attacking": carl_attack,
		"hurt": carl_hurt
	}
	
	# Different character classes/variants
	create_character_variant("warrior", Color(0.6, 0.2, 0.2))
	create_character_variant("mage", Color(0.2, 0.2, 0.6))
	create_character_variant("rogue", Color(0.2, 0.4, 0.2))

func create_player_sprite(state: String) -> ImageTexture:
	var image := Image.create(CHARACTER_SIZE.x, CHARACTER_SIZE.y, false, Image.FORMAT_RGBA8)
	
	match state:
		"idle":
			draw_player_idle(image)
		"walking":
			draw_player_walking(image)
		"attacking":
			draw_player_attacking(image)
		"hurt":
			draw_player_hurt(image)
	
	var texture := ImageTexture.create_from_image(image)
	loaded_textures["player_" + state] = texture
	return texture

func draw_player_idle(image: Image) -> void:
	var colors := color_palettes["character"]
	
	# Head
	draw_pixel_rect(image, Vector2(6, 2), Vector2(4, 4), colors["skin"])
	
	# Hair
	draw_pixel_rect(image, Vector2(5, 1), Vector2(6, 2), colors["hair"])
	
	# Eyes
	image.set_pixel(6, 3, Color.BLACK)
	image.set_pixel(9, 3, Color.BLACK)
	
	# Body
	draw_pixel_rect(image, Vector2(5, 6), Vector2(6, 8), colors["clothes"])
	
	# Arms
	draw_pixel_rect(image, Vector2(3, 8), Vector2(2, 6), colors["skin"])
	draw_pixel_rect(image, Vector2(11, 8), Vector2(2, 6), colors["skin"])
	
	# Legs
	draw_pixel_rect(image, Vector2(6, 14), Vector2(2, 8), colors["clothes"])
	draw_pixel_rect(image, Vector2(8, 14), Vector2(2, 8), colors["clothes"])
	
	# Feet
	draw_pixel_rect(image, Vector2(5, 22), Vector2(3, 2), Color.BLACK)
	draw_pixel_rect(image, Vector2(8, 22), Vector2(3, 2), Color.BLACK)

func draw_player_walking(image: Image) -> void:
	draw_player_idle(image)
	# Add subtle position changes for walking animation
	# This would be part of an animated sprite sheet in a real implementation
	# For now, just shift the legs slightly
	var colors := color_palettes["character"]
	
	# Clear original legs
	draw_pixel_rect(image, Vector2(6, 14), Vector2(4, 10), Color.TRANSPARENT)
	
	# Draw walking legs
	draw_pixel_rect(image, Vector2(5, 14), Vector2(2, 8), colors["clothes"]) # Left leg forward
	draw_pixel_rect(image, Vector2(9, 15), Vector2(2, 7), colors["clothes"]) # Right leg back

func draw_player_attacking(image: Image) -> void:
	draw_player_idle(image)
	var colors := color_palettes["character"]
	
	# Draw sword
	draw_pixel_line(image, Vector2(12, 4), Vector2(15, 7), colors["metal"])
	draw_pixel_rect(image, Vector2(14, 2), Vector2(2, 2), colors["metal"]) # Sword blade
	
	# Extend attacking arm
	draw_pixel_rect(image, Vector2(11, 8), Vector2(4, 2), colors["skin"])

func draw_player_hurt(image: Image) -> void:
	draw_player_idle(image)
	# Add red tint and slightly different pose
	var hurt_color := Color(1.0, 0.6, 0.6)
	
	# Apply hurt effect by overlaying red tint
	for x in range(CHARACTER_SIZE.x):
		for y in range(CHARACTER_SIZE.y):
			var current_pixel := image.get_pixel(x, y)
			if current_pixel.a > 0:
				image.set_pixel(x, y, current_pixel.lerp(hurt_color, 0.3))

func create_character_variant(variant_name: String, primary_color: Color) -> void:
	# Create character variants with different color schemes
	var base_sprite := sprite_sheets["player"]["idle"]
	# In a full implementation, you'd create color-swapped versions
	sprite_sheets[variant_name] = sprite_sheets["player"].duplicate()

func create_enemy_sprites() -> void:
	var enemy_types := [
		{"name": "goblin", "color": Color(0.3, 0.6, 0.2), "size": Vector2(14, 20)},
		{"name": "orc", "color": Color(0.4, 0.6, 0.2), "size": Vector2(16, 24)},
		{"name": "skeleton", "color": Color(0.9, 0.9, 0.8), "size": Vector2(16, 24)},
		{"name": "spider", "color": Color(0.2, 0.1, 0.1), "size": Vector2(20, 16)},
		{"name": "bat", "color": Color(0.3, 0.2, 0.3), "size": Vector2(16, 12)}
	]
	
	for enemy in enemy_types:
		create_enemy_sprite(enemy["name"], enemy["color"], enemy["size"])

func create_enemy_sprite(enemy_name: String, primary_color: Color, size: Vector2) -> void:
	var states := ["idle", "attacking", "hurt", "death"]
	sprite_sheets[enemy_name] = {}
	
	for state in states:
		var image := Image.create(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
		
		match enemy_name:
			"goblin":
				draw_goblin(image, state, primary_color)
			"orc":
				draw_orc(image, state, primary_color)
			"skeleton":
				draw_skeleton(image, state, primary_color)
			"spider":
				draw_spider(image, state, primary_color)
			"bat":
				draw_bat(image, state, primary_color)
		
		var texture := ImageTexture.create_from_image(image)
		sprite_sheets[enemy_name][state] = texture
		loaded_textures[enemy_name + "_" + state] = texture

func draw_goblin(image: Image, state: String, color: Color) -> void:
	match state:
		"idle":
			# Head
			draw_pixel_rect(image, Vector2(5, 2), Vector2(4, 4), color)
			# Eyes (red)
			image.set_pixel(5, 3, Color.RED)
			image.set_pixel(8, 3, Color.RED)
			# Body
			draw_pixel_rect(image, Vector2(4, 6), Vector2(6, 8), color.darkened(0.2))
			# Arms
			draw_pixel_rect(image, Vector2(2, 8), Vector2(2, 4), color)
			draw_pixel_rect(image, Vector2(10, 8), Vector2(2, 4), color)
			# Legs
			draw_pixel_rect(image, Vector2(5, 14), Vector2(2, 6), color.darkened(0.1))
			draw_pixel_rect(image, Vector2(7, 14), Vector2(2, 6), color.darkened(0.1))
		"attacking":
			draw_goblin(image, "idle", color)
			# Add weapon
			draw_pixel_line(image, Vector2(12, 6), Vector2(14, 8), Color(0.6, 0.4, 0.2))
		"hurt":
			draw_goblin(image, "idle", color.lerp(Color.RED, 0.4))
		"death":
			# Fallen over
			draw_pixel_rect(image, Vector2(2, 8), Vector2(8, 4), color)

func draw_orc(image: Image, state: String, color: Color) -> void:
	# Similar pattern but larger and more intimidating
	match state:
		"idle":
			# Head
			draw_pixel_rect(image, Vector2(6, 2), Vector2(4, 4), color)
			# Tusks
			image.set_pixel(5, 5, Color.WHITE)
			image.set_pixel(10, 5, Color.WHITE)
			# Eyes
			image.set_pixel(6, 3, Color.RED)
			image.set_pixel(9, 3, Color.RED)
			# Body (larger)
			draw_pixel_rect(image, Vector2(4, 6), Vector2(8, 10), color.darkened(0.2))
			# Arms
			draw_pixel_rect(image, Vector2(2, 8), Vector2(2, 6), color)
			draw_pixel_rect(image, Vector2(12, 8), Vector2(2, 6), color)
			# Legs
			draw_pixel_rect(image, Vector2(5, 16), Vector2(3, 8), color.darkened(0.1))
			draw_pixel_rect(image, Vector2(8, 16), Vector2(3, 8), color.darkened(0.1))
		"attacking":
			draw_orc(image, "idle", color)
			# Add large axe
			draw_pixel_rect(image, Vector2(12, 4), Vector2(4, 2), Color(0.6, 0.4, 0.2))
			draw_pixel_line(image, Vector2(14, 6), Vector2(14, 10), Color(0.4, 0.2, 0.1))
		"hurt":
			draw_orc(image, "idle", color.lerp(Color.RED, 0.4))
		"death":
			draw_pixel_rect(image, Vector2(2, 10), Vector2(12, 6), color)

func draw_skeleton(image: Image, state: String, color: Color) -> void:
	match state:
		"idle":
			# Skull
			draw_pixel_rect(image, Vector2(6, 2), Vector2(4, 4), color)
			# Eye sockets
			image.set_pixel(6, 3, Color.BLACK)
			image.set_pixel(9, 3, Color.BLACK)
			# Glowing eyes
			image.set_pixel(6, 3, Color.CYAN)
			image.set_pixel(9, 3, Color.CYAN)
			# Rib cage
			draw_pixel_line(image, Vector2(7, 7), Vector2(7, 13), color)
			draw_pixel_line(image, Vector2(8, 7), Vector2(8, 13), color)
			# Arms
			draw_pixel_line(image, Vector2(4, 8), Vector2(6, 10), color)
			draw_pixel_line(image, Vector2(10, 10), Vector2(12, 8), color)
			# Legs
			draw_pixel_line(image, Vector2(6, 14), Vector2(6, 22), color)
			draw_pixel_line(image, Vector2(9, 14), Vector2(9, 22), color)
		"attacking":
			draw_skeleton(image, "idle", color)
			# Add sword
			draw_pixel_line(image, Vector2(12, 6), Vector2(15, 9), color)
		"hurt":
			draw_skeleton(image, "idle", color.lerp(Color.RED, 0.3))
		"death":
			# Collapsed bones
			for i in range(8):
				var x := 4 + i
				var y := 12 + randi() % 4
				image.set_pixel(x, y, color)

func draw_spider(image: Image, state: String, color: Color) -> void:
	match state:
		"idle":
			# Body
			draw_pixel_rect(image, Vector2(8, 6), Vector2(4, 6), color)
			# Legs (4 pairs)
			for i in range(4):
				var leg_y := 7 + i
				# Left legs
				draw_pixel_line(image, Vector2(8, leg_y), Vector2(4, leg_y + 2), color)
				# Right legs
				draw_pixel_line(image, Vector2(12, leg_y), Vector2(16, leg_y + 2), color)
			# Eyes
			image.set_pixel(9, 7, Color.RED)
			image.set_pixel(10, 7, Color.RED)
		"attacking":
			draw_spider(image, "idle", color)
			# Fangs
			image.set_pixel(8, 8, Color.WHITE)
			image.set_pixel(11, 8, Color.WHITE)
		"hurt":
			draw_spider(image, "idle", color.lerp(Color.RED, 0.4))
		"death":
			# Curled up
			draw_pixel_rect(image, Vector2(8, 8), Vector2(4, 4), color)

func draw_bat(image: Image, state: String, color: Color) -> void:
	match state:
		"idle":
			# Body
			draw_pixel_rect(image, Vector2(7, 6), Vector2(2, 4), color)
			# Wings spread
			draw_pixel_rect(image, Vector2(3, 5), Vector2(4, 2), color.darkened(0.3))
			draw_pixel_rect(image, Vector2(9, 5), Vector2(4, 2), color.darkened(0.3))
			# Eyes
			image.set_pixel(7, 6, Color.RED)
			image.set_pixel(8, 6, Color.RED)
		"attacking":
			draw_bat(image, "idle", color)
			# Wings flapping (different position)
			draw_pixel_rect(image, Vector2(3, 4), Vector2(4, 3), color.darkened(0.3))
			draw_pixel_rect(image, Vector2(9, 4), Vector2(4, 3), color.darkened(0.3))
		"hurt":
			draw_bat(image, "idle", color.lerp(Color.RED, 0.4))
		"death":
			# Fallen
			draw_pixel_rect(image, Vector2(6, 9), Vector2(4, 2), color)

func create_boss_sprites() -> void:
	var bosses := [
		{"name": "troll_king", "size": Vector2(32, 40)},
		{"name": "dragon", "size": Vector2(48, 32)},
		{"name": "lich", "size": Vector2(24, 32)},
		{"name": "demon_lord", "size": Vector2(32, 48)}
	]
	
	for boss in bosses:
		create_boss_sprite(boss["name"], boss["size"])

func create_boss_sprite(boss_name: String, size: Vector2) -> void:
	var states := ["idle", "attacking", "special", "hurt"]
	sprite_sheets[boss_name] = {}
	
	for state in states:
		var image := Image.create(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
		
		match boss_name:
			"troll_king":
				draw_troll_king(image, state, size)
			"dragon":
				draw_dragon(image, state, size)
			"lich":
				draw_lich(image, state, size)
			"demon_lord":
				draw_demon_lord(image, state, size)
		
		var texture := ImageTexture.create_from_image(image)
		sprite_sheets[boss_name][state] = texture
		loaded_textures[boss_name + "_" + state] = texture

func draw_troll_king(image: Image, state: String, size: Vector2) -> void:
	var troll_color := Color(0.4, 0.6, 0.3)
	
	match state:
		"idle":
			# Large head
			draw_pixel_rect(image, Vector2(10, 4), Vector2(12, 10), troll_color)
			# Crown
			draw_pixel_rect(image, Vector2(8, 2), Vector2(16, 4), Color.GOLD)
			# Eyes
			image.set_pixel(13, 8, Color.RED)
			image.set_pixel(18, 8, Color.RED)
			# Massive body
			draw_pixel_rect(image, Vector2(6, 14), Vector2(20, 20), troll_color.darkened(0.2))
			# Arms
			draw_pixel_rect(image, Vector2(2, 18), Vector2(4, 12), troll_color)
			draw_pixel_rect(image, Vector2(26, 18), Vector2(4, 12), troll_color)
			# Legs
			draw_pixel_rect(image, Vector2(10, 34), Vector2(6, 6), troll_color.darkened(0.1))
			draw_pixel_rect(image, Vector2(16, 34), Vector2(6, 6), troll_color.darkened(0.1))
		"attacking":
			draw_troll_king(image, "idle", size)
			# Add club
			draw_pixel_rect(image, Vector2(30, 10), Vector2(6, 20), Color(0.4, 0.2, 0.1))
		"special":
			draw_troll_king(image, "idle", size)
			# Add magic aura
			for i in range(5):
				var angle := i * PI * 2.0 / 5.0
				var x := int(16 + cos(angle) * 20)
				var y := int(20 + sin(angle) * 15)
				if x >= 0 and x < size.x and y >= 0 and y < size.y:
					image.set_pixel(x, y, Color.PURPLE)
		"hurt":
			draw_troll_king(image, "idle", size)
			# Apply hurt tint
			apply_hurt_effect(image)

func draw_dragon(image: Image, state: String, size: Vector2) -> void:
	var dragon_color := Color(0.8, 0.2, 0.2)
	
	match state:
		"idle":
			# Head
			draw_pixel_rect(image, Vector2(32, 8), Vector2(12, 8), dragon_color)
			# Neck
			draw_pixel_rect(image, Vector2(24, 12), Vector2(8, 4), dragon_color)
			# Body
			draw_pixel_rect(image, Vector2(8, 16), Vector2(24, 12), dragon_color.darkened(0.1))
			# Wings
			draw_pixel_rect(image, Vector2(4, 8), Vector2(8, 16), dragon_color.darkened(0.3))
			draw_pixel_rect(image, Vector2(36, 8), Vector2(8, 16), dragon_color.darkened(0.3))
			# Tail
			draw_pixel_line(image, Vector2(8, 22), Vector2(2, 28), dragon_color)
			# Eyes
			image.set_pixel(36, 10, Color.YELLOW)
			image.set_pixel(39, 10, Color.YELLOW)
		"attacking":
			draw_dragon(image, "idle", size)
			# Add fire breath
			for i in range(8):
				var x := 44 + i
				var y := 12 + randi() % 4
				if x < size.x and y < size.y:
					image.set_pixel(x, y, Color.ORANGE if i % 2 == 0 else Color.RED)
		"special":
			draw_dragon(image, "idle", size)
			# Glowing effect
			apply_glow_effect(image, Color.ORANGE)
		"hurt":
			draw_dragon(image, "idle", size)
			apply_hurt_effect(image)

func draw_lich(image: Image, state: String, size: Vector2) -> void:
	var lich_color := Color(0.8, 0.8, 0.9)
	
	match state:
		"idle":
			# Skull
			draw_pixel_rect(image, Vector2(8, 4), Vector2(8, 8), lich_color)
			# Glowing eyes
			image.set_pixel(10, 6, Color.CYAN)
			image.set_pixel(13, 6, Color.CYAN)
			# Robes
			draw_pixel_rect(image, Vector2(6, 12), Vector2(12, 16), Color(0.2, 0.1, 0.3))
			# Staff
			draw_pixel_line(image, Vector2(18, 8), Vector2(18, 24), Color(0.4, 0.2, 0.1))
			# Orb on staff
			draw_pixel_rect(image, Vector2(17, 6), Vector2(3, 3), Color.PURPLE)
		"attacking":
			draw_lich(image, "idle", size)
			# Magic missile
			for i in range(3):
				var x := 20 + i * 2
				var y := 12 + i
				if x < size.x and y < size.y:
					image.set_pixel(x, y, Color.PURPLE)
		"special":
			draw_lich(image, "idle", size)
			# Dark magic aura
			apply_glow_effect(image, Color.PURPLE)
		"hurt":
			draw_lich(image, "idle", size)
			apply_hurt_effect(image)

func draw_demon_lord(image: Image, state: String, size: Vector2) -> void:
	var demon_color := Color(0.6, 0.1, 0.1)
	
	match state:
		"idle":
			# Head with horns
			draw_pixel_rect(image, Vector2(12, 6), Vector2(8, 6), demon_color)
			# Horns
			image.set_pixel(11, 4, Color.BLACK)
			image.set_pixel(20, 4, Color.BLACK)
			image.set_pixel(10, 2, Color.BLACK)
			image.set_pixel(21, 2, Color.BLACK)
			# Eyes (glowing)
			image.set_pixel(14, 8, Color.ORANGE)
			image.set_pixel(17, 8, Color.ORANGE)
			# Large body
			draw_pixel_rect(image, Vector2(8, 12), Vector2(16, 24), demon_color.darkened(0.2))
			# Wings
			draw_pixel_rect(image, Vector2(2, 10), Vector2(6, 20), Color.BLACK)
			draw_pixel_rect(image, Vector2(24, 10), Vector2(6, 20), Color.BLACK)
			# Arms
			draw_pixel_rect(image, Vector2(4, 16), Vector2(4, 12), demon_color)
			draw_pixel_rect(image, Vector2(24, 16), Vector2(4, 12), demon_color)
			# Legs
			draw_pixel_rect(image, Vector2(10, 36), Vector2(4, 8), demon_color)
			draw_pixel_rect(image, Vector2(18, 36), Vector2(4, 8), demon_color)
		"attacking":
			draw_demon_lord(image, "idle", size)
			# Claws extended
			draw_pixel_line(image, Vector2(28, 20), Vector2(30, 18), Color.WHITE)
			draw_pixel_line(image, Vector2(28, 22), Vector2(30, 20), Color.WHITE)
		"special":
			draw_demon_lord(image, "idle", size)
			# Hellfire aura
			apply_glow_effect(image, Color.RED)
		"hurt":
			draw_demon_lord(image, "idle", size)
			apply_hurt_effect(image)

func create_item_sprites() -> void:
	var items := [
		"sword", "shield", "potion_health", "potion_mana",
		"key", "gold", "gem", "scroll", "ring", "amulet",
		"bow", "arrow", "staff", "wand", "book", "food"
	]
	
	for item_name in items:
		create_item_sprite(item_name)

func create_item_sprite(item_name: String) -> void:
	var image := Image.create(UI_ICON_SIZE.x, UI_ICON_SIZE.y, false, Image.FORMAT_RGBA8)
	
	match item_name:
		"sword":
			# Blade
			draw_pixel_line(image, Vector2(8, 2), Vector2(8, 12), Color(0.8, 0.8, 0.9))
			# Crossguard
			draw_pixel_line(image, Vector2(6, 10), Vector2(10, 10), Color(0.6, 0.5, 0.4))
			# Handle
			draw_pixel_rect(image, Vector2(7, 11), Vector2(2, 4), Color(0.4, 0.2, 0.1))
			
		"shield":
			# Shield shape
			draw_pixel_rect(image, Vector2(5, 3), Vector2(6, 10), Color(0.6, 0.4, 0.2))
			# Boss
			draw_pixel_rect(image, Vector2(7, 7), Vector2(2, 2), Color(0.8, 0.8, 0.9))
			# Border
			draw_pixel_outline(image, Vector2(5, 3), Vector2(6, 10), Color(0.4, 0.2, 0.1))
			
		"potion_health":
			# Bottle
			draw_pixel_rect(image, Vector2(6, 5), Vector2(4, 8), Color(0.9, 0.9, 1.0))
			# Cork
			draw_pixel_rect(image, Vector2(7, 3), Vector2(2, 2), Color(0.6, 0.4, 0.2))
			# Health liquid
			draw_pixel_rect(image, Vector2(7, 6), Vector2(2, 6), Color.RED)
			
		"potion_mana":
			# Bottle
			draw_pixel_rect(image, Vector2(6, 5), Vector2(4, 8), Color(0.9, 0.9, 1.0))
			# Cork
			draw_pixel_rect(image, Vector2(7, 3), Vector2(2, 2), Color(0.6, 0.4, 0.2))
			# Mana liquid
			draw_pixel_rect(image, Vector2(7, 6), Vector2(2, 6), Color.BLUE)
			
		"key":
			# Key shaft
			draw_pixel_rect(image, Vector2(4, 8), Vector2(8, 1), Color(0.8, 0.8, 0.9))
			# Key head
			draw_pixel_rect(image, Vector2(3, 6), Vector2(3, 3), Color(0.8, 0.8, 0.9))
			# Key teeth
			image.set_pixel(11, 7, Color(0.8, 0.8, 0.9))
			image.set_pixel(11, 9, Color(0.8, 0.8, 0.9))
			
		"gold":
			# Gold pile
			for i in range(3):
				for j in range(3):
					var x := 6 + i + randi() % 2
					var y := 10 + j
					if x < UI_ICON_SIZE.x and y < UI_ICON_SIZE.y:
						image.set_pixel(x, y, Color.GOLD if (i + j) % 2 == 0 else Color.YELLOW)
		
		"gem":
			# Diamond shape
			var gem_points := [Vector2(8, 4), Vector2(10, 6), Vector2(8, 12), Vector2(6, 6)]
			draw_pixel_polygon(image, gem_points, Color.CYAN)
			# Highlight
			image.set_pixel(8, 6, Color.WHITE)
		
		_:
			# Default item (placeholder)
			draw_pixel_rect(image, Vector2(4, 4), Vector2(8, 8), Color.GRAY)
	
	var texture := ImageTexture.create_from_image(image)
	sprite_sheets[item_name] = texture
	loaded_textures[item_name] = texture

func create_environment_sprites() -> void:
	var env_elements := [
		"wall_stone", "floor_stone", "door_closed", "door_open",
		"chest_closed", "chest_open", "stairs_up", "stairs_down",
		"trap_spikes", "trap_pit", "water", "lava", "tree", "rock"
	]
	
	for element in env_elements:
		create_environment_sprite(element)

func create_environment_sprite(element_name: String) -> void:
	var image := Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	var colors := color_palettes["dungeon"]
	
	match element_name:
		"wall_stone":
			# Stone wall texture
			image.fill(colors["wall"])
			# Add stone pattern
			for i in range(4):
				for j in range(4):
					if (i + j) % 3 == 0:
						var x := i * 4 + randi() % 2
						var y := j * 4 + randi() % 2
						if x < TILE_SIZE and y < TILE_SIZE:
							image.set_pixel(x, y, colors["wall"].lightened(0.2))
		
		"floor_stone":
			# Stone floor
			image.fill(colors["floor"])
			# Add subtle variations
			for i in range(16):
				var x := randi() % TILE_SIZE
				var y := randi() % TILE_SIZE
				image.set_pixel(x, y, colors["floor"].darkened(0.1) if i % 2 == 0 else colors["floor"].lightened(0.1))
		
		"door_closed":
			# Door frame
			draw_pixel_outline(image, Vector2.ZERO, Vector2(TILE_SIZE, TILE_SIZE), colors["wall"])
			# Door
			draw_pixel_rect(image, Vector2(2, 2), Vector2(TILE_SIZE-4, TILE_SIZE-4), colors["door"])
			# Door handle
			image.set_pixel(TILE_SIZE-4, TILE_SIZE/2, Color.YELLOW)
		
		"door_open":
			# Door frame
			draw_pixel_outline(image, Vector2.ZERO, Vector2(TILE_SIZE, TILE_SIZE), colors["wall"])
			# Open space
			draw_pixel_rect(image, Vector2(2, 2), Vector2(TILE_SIZE-4, TILE_SIZE-4), colors["floor"])
		
		"chest_closed":
			# Chest body
			draw_pixel_rect(image, Vector2(3, 8), Vector2(10, 6), Color(0.4, 0.2, 0.1))
			# Chest lid
			draw_pixel_rect(image, Vector2(3, 6), Vector2(10, 2), Color(0.5, 0.3, 0.2))
			# Lock
			draw_pixel_rect(image, Vector2(7, 9), Vector2(2, 2), Color.GOLD)
		
		"chest_open":
			# Chest body
			draw_pixel_rect(image, Vector2(3, 8), Vector2(10, 6), Color(0.4, 0.2, 0.1))
			# Open lid
			draw_pixel_rect(image, Vector2(3, 2), Vector2(10, 2), Color(0.5, 0.3, 0.2))
			# Treasure glow
			image.set_pixel(8, 10, Color.GOLD)
		
		"stairs_up":
			# Steps
			for i in range(4):
				var y := 12 - i * 3
				draw_pixel_rect(image, Vector2(2 + i, y), Vector2(TILE_SIZE - 4 - i * 2, 2), colors["wall"])
		
		"stairs_down":
			# Steps going down
			for i in range(4):
				var y := 4 + i * 3
				draw_pixel_rect(image, Vector2(2 + i, y), Vector2(TILE_SIZE - 4 - i * 2, 2), colors["wall"])
		
		_:
			# Default tile
			image.fill(Color.GRAY)
	
	var texture := ImageTexture.create_from_image(image)
	sprite_sheets[element_name] = texture
	loaded_textures[element_name] = texture

func create_ui_sprites() -> void:
	var ui_elements := [
		"button_normal", "button_hover", "button_pressed",
		"panel_bg", "progress_bg", "progress_fill",
		"icon_hp", "icon_mana", "icon_xp", "icon_gold",
		"cursor", "arrow_up", "arrow_down", "arrow_left", "arrow_right"
	]
	
	for element in ui_elements:
		create_ui_sprite(element)

func create_ui_sprite(element_name: String) -> void:
	var image := Image.create(UI_ICON_SIZE.x, UI_ICON_SIZE.y, false, Image.FORMAT_RGBA8)
	var colors := color_palettes["ui"]
	
	match element_name:
		"button_normal":
			draw_pixel_rect(image, Vector2.ZERO, UI_ICON_SIZE, colors["panel"])
			draw_pixel_outline(image, Vector2.ZERO, UI_ICON_SIZE, colors["border"])
		
		"button_hover":
			draw_pixel_rect(image, Vector2.ZERO, UI_ICON_SIZE, colors["panel"].lightened(0.2))
			draw_pixel_outline(image, Vector2.ZERO, UI_ICON_SIZE, colors["border"].lightened(0.2))
		
		"icon_hp":
			# Heart shape
			var heart_points := [
				Vector2(8, 6), Vector2(6, 4), Vector2(4, 6),
				Vector2(4, 8), Vector2(8, 12), Vector2(12, 8),
				Vector2(12, 6), Vector2(10, 4)
			]
			draw_pixel_polygon(image, heart_points, Color.RED)
		
		"icon_mana":
			# Crystal shape
			var crystal_points := [
				Vector2(8, 2), Vector2(12, 6), Vector2(10, 10),
				Vector2(8, 14), Vector2(6, 10), Vector2(4, 6)
			]
			draw_pixel_polygon(image, crystal_points, Color.BLUE)
		
		"icon_xp":
			# Star shape
			draw_pixel_star(image, Vector2(8, 8), 5, Color.YELLOW)
		
		"icon_gold":
			# Coin
			draw_pixel_circle(image, Vector2(8, 8), 6, Color.GOLD)
			draw_pixel_circle(image, Vector2(8, 8), 4, Color.YELLOW)
		
		_:
			# Default UI element
			draw_pixel_rect(image, Vector2.ZERO, UI_ICON_SIZE, colors["panel"])
	
	var texture := ImageTexture.create_from_image(image)
	sprite_sheets[element_name] = texture
	loaded_textures[element_name] = texture

func create_effect_sprites() -> void:
	var effects := [
		"explosion", "fire", "ice", "poison", "heal",
		"magic_missile", "lightning", "shield_effect",
		"damage_numbers", "level_up"
	]
	
	for effect in effects:
		create_effect_sprite(effect)

func create_effect_sprite(effect_name: String) -> void:
	var image := Image.create(EFFECT_SIZE.x, EFFECT_SIZE.y, false, Image.FORMAT_RGBA8)
	var colors := color_palettes["effects"]
	
	match effect_name:
		"explosion":
			# Explosion burst
			draw_pixel_circle(image, Vector2(16, 16), 12, Color.ORANGE)
			draw_pixel_circle(image, Vector2(16, 16), 8, Color.RED)
			draw_pixel_circle(image, Vector2(16, 16), 4, Color.YELLOW)
		
		"fire":
			# Flame shape
			for y in range(EFFECT_SIZE.y):
				for x in range(EFFECT_SIZE.x):
					var dist_from_center := Vector2(x - 16, y - 16).length()
					var flame_intensity := 1.0 - (dist_from_center / 16.0)
					if flame_intensity > 0 and randf() < flame_intensity:
						var flame_color := Color.ORANGE.lerp(Color.RED, randf())
						if randf() > 0.7:
							flame_color = Color.YELLOW
						image.set_pixel(x, y, flame_color)
		
		"ice":
			# Ice crystals
			draw_pixel_star(image, Vector2(16, 16), 8, colors["ice"])
			draw_pixel_star(image, Vector2(8, 12), 4, colors["ice"])
			draw_pixel_star(image, Vector2(24, 20), 4, colors["ice"])
		
		"heal":
			# Plus sign with glow
			draw_pixel_rect(image, Vector2(14, 8), Vector2(4, 16), Color.GREEN)
			draw_pixel_rect(image, Vector2(8, 14), Vector2(16, 4), Color.GREEN)
			# Sparkles
			for i in range(8):
				var x := 8 + randi() % 16
				var y := 8 + randi() % 16
				image.set_pixel(x, y, Color.WHITE)
		
		_:
			# Default effect
			draw_pixel_circle(image, Vector2(16, 16), 8, Color.WHITE)
	
	var texture := ImageTexture.create_from_image(image)
	sprite_sheets[effect_name] = texture
	loaded_textures[effect_name] = texture

# Helper drawing functions
func draw_pixel_rect(image: Image, pos: Vector2, size: Vector2, color: Color) -> void:
	for x in range(int(pos.x), int(pos.x + size.x)):
		for y in range(int(pos.y), int(pos.y + size.y)):
			if x >= 0 and x < image.get_width() and y >= 0 and y < image.get_height():
				image.set_pixel(x, y, color)

func draw_pixel_outline(image: Image, pos: Vector2, size: Vector2, color: Color) -> void:
	# Top and bottom lines
	for x in range(int(pos.x), int(pos.x + size.x)):
		image.set_pixel(x, int(pos.y), color)
		image.set_pixel(x, int(pos.y + size.y - 1), color)
	
	# Left and right lines
	for y in range(int(pos.y), int(pos.y + size.y)):
		image.set_pixel(int(pos.x), y, color)
		image.set_pixel(int(pos.x + size.x - 1), y, color)

func draw_pixel_line(image: Image, from: Vector2, to: Vector2, color: Color) -> void:
	var points := get_line_points(from, to)
	for point in points:
		if point.x >= 0 and point.x < image.get_width() and point.y >= 0 and point.y < image.get_height():
			image.set_pixel(int(point.x), int(point.y), color)

func get_line_points(from: Vector2, to: Vector2) -> Array:
	var points := []
	var dx := abs(to.x - from.x)
	var dy := abs(to.y - from.y)
	var sx := 1 if from.x < to.x else -1
	var sy := 1 if from.y < to.y else -1
	var err := dx - dy
	
	var current := from
	
	while true:
		points.append(current)
		
		if current == to:
			break
		
		var e2 := 2 * err
		if e2 > -dy:
			err -= dy
			current.x += sx
		if e2 < dx:
			err += dx
			current.y += sy
	
	return points

func draw_pixel_circle(image: Image, center: Vector2, radius: int, color: Color) -> void:
	for x in range(-radius, radius + 1):
		for y in range(-radius, radius + 1):
			if x * x + y * y <= radius * radius:
				var px := int(center.x + x)
				var py := int(center.y + y)
				if px >= 0 and px < image.get_width() and py >= 0 and py < image.get_height():
					image.set_pixel(px, py, color)

func draw_pixel_polygon(image: Image, points: Array, color: Color) -> void:
	# Simple polygon fill (this is a simplified version)
	for point in points:
		if point.x >= 0 and point.x < image.get_width() and point.y >= 0 and point.y < image.get_height():
			image.set_pixel(int(point.x), int(point.y), color)
	
	# Connect points
	for i in range(points.size()):
		var next_i := (i + 1) % points.size()
		draw_pixel_line(image, points[i], points[next_i], color)

func draw_pixel_star(image: Image, center: Vector2, radius: int, color: Color) -> void:
	var num_points := 5
	for i in range(num_points * 2):
		var angle := i * PI / num_points
		var star_radius := radius if i % 2 == 0 else radius / 2
		var x := int(center.x + cos(angle) * star_radius)
		var y := int(center.y + sin(angle) * star_radius)
		if x >= 0 and x < image.get_width() and y >= 0 and y < image.get_height():
			image.set_pixel(x, y, color)

func apply_hurt_effect(image: Image) -> void:
	var hurt_color := Color(1.0, 0.6, 0.6)
	for x in range(image.get_width()):
		for y in range(image.get_height()):
			var current_pixel := image.get_pixel(x, y)
			if current_pixel.a > 0:
				image.set_pixel(x, y, current_pixel.lerp(hurt_color, 0.4))

func apply_glow_effect(image: Image, glow_color: Color) -> void:
	for x in range(image.get_width()):
		for y in range(image.get_height()):
			var current_pixel := image.get_pixel(x, y)
			if current_pixel.a > 0:
				image.set_pixel(x, y, current_pixel.lerp(glow_color, 0.3))

# Animation setup
func setup_animations() -> void:
	# Define animation sequences for different sprites
	animation_data = {
		"player": {
			"idle": {"frames": ["player_idle"], "duration": 1.0, "loop": true},
			"walk": {"frames": ["player_idle", "player_walking"], "duration": 0.5, "loop": true},
			"attack": {"frames": ["player_attacking", "player_idle"], "duration": 0.3, "loop": false},
			"hurt": {"frames": ["player_hurt"], "duration": 0.2, "loop": false}
		},
		
		"goblin": {
			"idle": {"frames": ["goblin_idle"], "duration": 1.0, "loop": true},
			"attack": {"frames": ["goblin_attacking", "goblin_idle"], "duration": 0.4, "loop": false},
			"hurt": {"frames": ["goblin_hurt"], "duration": 0.2, "loop": false},
			"death": {"frames": ["goblin_death"], "duration": 0.5, "loop": false}
		}
		
		# Add more animation definitions for other sprites
	}

# Utility functions
func get_sprite(sprite_name: String, state: String = "") -> Texture2D:
	if state != "" and sprite_sheets.has(sprite_name) and sprite_sheets[sprite_name].has(state):
		return sprite_sheets[sprite_name][state]
	elif loaded_textures.has(sprite_name):
		return loaded_textures[sprite_name]
	else:
		return null

func get_random_variation(base_sprite: String, variations: Array = []) -> Texture2D:
	if variations.is_empty():
		return get_sprite(base_sprite)
	
	var variation := variations[randi() % variations.size()]
	return get_sprite(variation) if get_sprite(variation) else get_sprite(base_sprite)

func create_sprite_node(sprite_name: String, state: String = "") -> Sprite2D:
	var sprite := Sprite2D.new()
	var texture := get_sprite(sprite_name, state)
	if texture:
		sprite.texture = texture
		# Ensure pixel perfect rendering
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite

# Export functions for external asset creation
func export_sprite_sheet(sheet_name: String, file_path: String) -> bool:
	if not sprite_sheets.has(sheet_name):
		return false
	
	var sheet := sprite_sheets[sheet_name]
	if typeof(sheet) == TYPE_DICTIONARY:
		# Export as multi-frame sheet
		var frame_width := CHARACTER_SIZE.x
		var frame_height := CHARACTER_SIZE.y
		var frames := sheet.keys()
		var sheet_width := frame_width * frames.size()
		var sheet_height := frame_height
		
		var combined_image := Image.create(sheet_width, sheet_height, false, Image.FORMAT_RGBA8)
		
		for i in range(frames.size()):
			var frame_name := frames[i]
			var frame_texture: ImageTexture = sheet[frame_name]
			var frame_image := frame_texture.get_image()
			
			combined_image.blit_rect(frame_image, Rect2(Vector2.ZERO, Vector2(frame_width, frame_height)), 
									Vector2(i * frame_width, 0))
		
		combined_image.save_png(file_path)
		return true
	
	return false

func print_asset_summary() -> void:
	print("\n=== Pixel Art Asset Summary ===")
	print("Total textures loaded: %d" % loaded_textures.size())
	print("Sprite sheets: %d" % sprite_sheets.size())
	
	print("\nSprite categories:")
	var categories := {}
	for sprite_name in sprite_sheets.keys():
		var category := "misc"
		if sprite_name in ["player", "warrior", "mage", "rogue"]:
			category = "characters"
		elif sprite_name in ["goblin", "orc", "skeleton", "spider", "bat"]:
			category = "enemies"  
		elif sprite_name in ["troll_king", "dragon", "lich", "demon_lord"]:
			category = "bosses"
		elif sprite_name in ["sword", "shield", "potion_health", "key"]:
			category = "items"
		elif sprite_name in ["wall_stone", "floor_stone", "door_closed"]:
			category = "environment"
		
		if not categories.has(category):
			categories[category] = 0
		categories[category] += 1
	
	for category in categories:
		print("  %s: %d sprites" % [category, categories[category]])
	
	print("\nAnimation data loaded: %d" % animation_data.size())
	print("=== Asset Summary Complete ===\n")