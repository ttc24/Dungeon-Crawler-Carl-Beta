extends Node
class_name GameConstants

## Centralized game constants to eliminate magic numbers throughout the codebase
## This improves maintainability and makes configuration changes easier

# =============================================================================
# CORE GAME SETTINGS
# =============================================================================

## Default screen dimensions for the dungeon grid
const DEFAULT_SCREEN_WIDTH: int = 50
const DEFAULT_SCREEN_HEIGHT: int = 30

## Tile system settings
const TILE_SIZE: int = 16

## Maximum number of floors in the game
const MAX_FLOORS: int = 18

# =============================================================================
# COMBAT SYSTEM
# =============================================================================

## Combat turn limits and timing
const MAX_COMBAT_TURNS: int = 100
const CRITICAL_HIT_CHANCE: float = 0.1
const CRITICAL_HIT_MULTIPLIER: float = 1.5
const MINIMUM_DAMAGE: int = 1

## Status effect durations
const POISON_DURATION: int = 3
const BURN_DURATION: int = 4
const FREEZE_DURATION: int = 2

## Status effect damage per turn
const POISON_DAMAGE_PER_TURN: int = 3
const BURN_DAMAGE_PER_TURN: int = 2

## Special ability chances
const FREEZE_CHANCE: float = 0.3
const DOUBLE_STRIKE_CHANCE: float = 0.25
const LIFESTEAL_MULTIPLIER: float = 0.3
const DOUBLE_STRIKE_DAMAGE_MULTIPLIER: float = 0.5

# =============================================================================
# FIELD OF VIEW SYSTEM
# =============================================================================

## Field of view radius for player visibility
const FOV_RADIUS: int = 6

## FOV visibility states
const FOV_UNSEEN: int = 0
const FOV_SEEN: int = 1
const FOV_CURRENTLY_VISIBLE: int = 2

# =============================================================================
# FLOOR GENERATION
# =============================================================================

## Performance limits for floor generation
const MAX_GENERATION_TIME_MS: int = 50

## Room generation settings
const MIN_BRANCH_LENGTH: int = 2
const MAX_BRANCH_LENGTH: int = 5

## Floor complexity scaling
const COMPLEXITY_BASE_DIVISOR: int = 3
const MAX_BASE_COMPLEXITY: int = 5

## Special room spawn chances
const MERCHANT_BASE_CHANCE: float = 0.3
const REST_ROOM_BASE_CHANCE: float = 0.4

## Boss floor frequency (every N floors)
const BOSS_FLOOR_FREQUENCY: int = 6

# =============================================================================
# LEVEL AND PROGRESSION
# =============================================================================

## Experience calculation base values
const XP_BASE_PER_LEVEL: int = 100
const XP_LEVEL_MULTIPLIER: float = 1.5

## Level up stat bonuses
const LEVEL_UP_HP_BASE: int = 5
const LEVEL_UP_HP_VARIANCE: int = 3
const LEVEL_UP_ATTACK_BASE: int = 1
const LEVEL_UP_ATTACK_VARIANCE: int = 2
const LEVEL_UP_DEFENSE_BASE: int = 1
const LEVEL_UP_DEFENSE_VARIANCE: int = 1

# =============================================================================
# SYSTEM PERFORMANCE
# =============================================================================

## Performance optimization thresholds
const COMPLEXITY_REDUCTION_THRESHOLD: float = 1.0  # 0.0 = full complexity, 1.0 = minimal
const PERFORMANCE_MODE_ENABLED: bool = false

# =============================================================================
# FLOOR LAYOUT TEMPLATES
# =============================================================================

## Standard room layouts for different floor types
const INTRO_FLOOR_CROSS_SIZE: int = 3
const BOSS_FLOOR_CHAMBER_WIDTH: int = 6
const BOSS_FLOOR_CHAMBER_HEIGHT: int = 4
const FINAL_FLOOR_CHAMBER_WIDTH: int = 12
const FINAL_FLOOR_CHAMBER_HEIGHT: int = 8

# =============================================================================
# UTILITY FUNCTIONS
# =============================================================================

## Calculate experience required for a specific level
static func get_xp_for_level(level: int) -> int:
	return int(XP_BASE_PER_LEVEL * pow(XP_LEVEL_MULTIPLIER, level - 1))

## Check if a coordinate is within screen bounds
static func is_valid_coordinate(x: int, y: int, width: int, height: int) -> bool:
	return x >= 0 and x < width and y >= 0 and y < height

## Clamp coordinate to screen bounds
static func clamp_to_screen(coord: Vector2i, width: int, height: int) -> Vector2i:
	return Vector2i(
		clamp(coord.x, 0, width - 1),
		clamp(coord.y, 0, height - 1)
	)

## Calculate distance between two points
static func manhattan_distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)