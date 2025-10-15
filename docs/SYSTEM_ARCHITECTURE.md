# Dungeon-Crawler-Carl System Architecture

This document explains how all game systems interact and provides a clear overview of the codebase structure.

## Core System Overview

```
Game Flow:
Main Scene → Dungeon Controller → Game Systems → Player Actions → Results
```

## System Hierarchy

### 1. Core Game Systems (Always Active)
- **Config**: Global configuration management
- **Save**: Game state persistence
- **GameConstants**: Centralized constants and magic numbers

### 2. Dungeon Management Systems
- **Dungeon**: Main game controller (coordinates all systems)
- **FloorGenerator**: Procedural floor layout creation
- **Player**: Player movement and input handling

### 3. Game Mechanics Systems
- **Combat**: Turn-based combat resolution
- **Inventory**: Item management and equipment
- **ModLoader**: JSON-based data modification system

### 4. Audio & UI Systems
- **Audio/EnhancedAudio**: Sound management
- **ResponsiveUI**: Dynamic UI scaling
- **UITheme**: Consistent visual styling

### 5. Advanced Features (Optional/Conditional)
- **Achievements**: Progress tracking
- **Tutorial**: New player guidance
- **Settings**: User preferences
- **DebugConsole**: Development tools

## System Interaction Map

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│     Config      │───▶│    Dungeon      │───▶│     Player      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                              │                         │
                              ▼                         ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│ FloorGenerator  │◀───│     Combat      │◀───│   Inventory     │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   ModLoader     │    │      Save       │    │      Audio      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Data Flow

### 1. Game Initialization
```
1. Config loads settings from config.json
2. Save attempts to load existing game state
3. Dungeon initializes with screen dimensions
4. FloorGenerator creates initial floor layout
5. Player spawns at designated position
6. UI systems activate and display game state
```

### 2. Player Turn Cycle
```
Player Input → Movement Validation → Room Change → Event Triggers
     │                │                   │             │
     ▼                ▼                   ▼             ▼
Input System → Dungeon Bounds Check → Floor Rules → Combat/Items/etc.
     │                │                   │             │
     ▼                ▼                   ▼             ▼
Audio Feedback → Position Update → Save State → UI Update
```

### 3. Combat Resolution
```
Combat Trigger → Combat.run() → Turn Processing → Status Effects → Result
       │              │              │              │         │
       ▼              ▼              ▼              ▼         ▼
   Enemy Data → Player Stats → Damage Calc → Effect Apply → XP/Loot
       │              │              │              │         │
       ▼              ▼              ▼              ▼         ▼
   Audio Play → Animation → UI Update → Save Update → Continue Game
```

## Key System Responsibilities

### Dungeon.gd (Main Controller)
**Primary Role**: Orchestrates all game systems and manages game state

**Responsibilities**:
- Initialize all game systems
- Handle player movement events
- Manage floor progression
- Coordinate save/load operations
- Process game rules and events

**Key Methods**:
- `_on_player_moved()`: Process player movement and trigger events
- `_generate_dungeon()`: Create floor layout using FloorGenerator
- `_update_fov()`: Handle field-of-view calculations
- `_paint_tilemaps()`: Update visual representation

### FloorGenerator.gd (Level Creation)
**Primary Role**: Create procedural floor layouts with consistent rules

**Responsibilities**:
- Generate floor maps based on floor number and type
- Place special rooms (boss, merchant, treasure, rest)
- Apply floor-specific rule modifications
- Optimize generation for performance

**Key Methods**:
- `generate_floor_layout()`: Main generation entry point
- `_generate_intro_floor()`: Tutorial floor layout
- `_generate_boss_floor()`: Boss encounter layouts
- `_generate_standard_floor()`: Regular floor generation

### Combat.gd (Battle System)
**Primary Role**: Resolve turn-based combat encounters

**Responsibilities**:
- Process combat turns for player and enemies
- Handle special abilities and status effects
- Calculate damage, experience, and loot
- Manage equipment bonuses

**Key Methods**:
- `run()`: Execute complete combat encounter
- `_process_turn()`: Handle individual combat turns
- `_process_status_effects()`: Apply poison, burn, freeze effects
- `_handle_victory()`: Process post-combat rewards

## Configuration System

### Constants Management
All magic numbers are centralized in `GameConstants.gd`:
```gdscript
# Combat settings
const MAX_COMBAT_TURNS: int = 100
const CRITICAL_HIT_CHANCE: float = 0.1

# Field of view
const FOV_RADIUS: int = 6

# Floor generation
const BOSS_FLOOR_FREQUENCY: int = 6
```

### Data Validation
All JSON data is validated through `DataSchemas.gd`:
```gdscript
# Standardized rule mod format
validate_rule_mods(rule_mods: Dictionary) -> Dictionary

# Consistent objective structure
validate_objective(objective: Dictionary) -> Dictionary
```

## Error Handling Strategy

### 1. Graceful Degradation
- Invalid configuration → Use defaults with warnings
- Missing files → Fallback to core functionality
- Corrupted save data → Start new game with notification

### 2. Validation Points
- JSON loading → Schema validation
- Player movement → Bounds checking
- Combat calculations → Stat validation
- Save operations → Data integrity checks

### 3. Debug Information
- All warnings logged to console
- Error states preserved for debugging
- Debug console available for testing

## Performance Considerations

### 1. Generation Optimization
```gdscript
# Time-limited generation
const MAX_GENERATION_TIME_MS: int = 50

# Complexity reduction for performance
static var complexity_reduction := 0.0  # 0.0 = full, 1.0 = minimal
```

### 2. Memory Management
- FOV textures reused when possible
- Combat objects are stateless (no persistent instances)
- Mod cache prevents repeated file reads

### 3. Update Cycles
- UI updates only when game state changes
- FOV recalculation only on player movement
- Audio managed through pooled AudioStreamPlayer2D nodes

## Modding System

### JSON Override System
```
1. Core data files in res://data/
2. Mod files in res://mods/ (same filenames)
3. ModLoader merges mod data with core data
4. Dictionaries merge by key, Arrays append
```

### Supported Modifications
- **Floor layouts**: Custom room arrangements
- **Rule modifications**: Environmental effects and mechanics
- **Enemy data**: Stats, abilities, loot tables
- **Item data**: Equipment stats and properties
- **Player data**: Starting stats and abilities

## Testing and Validation

### System Integration Points
1. **Config → Dungeon**: Screen dimensions and game rules
2. **Save → Dungeon**: Game state restoration
3. **Player → Dungeon**: Movement and event triggers
4. **FloorGenerator → Dungeon**: Layout application
5. **Combat → Save**: State persistence after battles

### Common Issues and Solutions
- **FOV texture corruption**: Validate dimensions before creation
- **Combat infinite loops**: Turn limit enforcement
- **Save file corruption**: JSON validation before loading
- **Performance degradation**: Generation time monitoring

This architecture provides clear separation of concerns while maintaining system cohesion through well-defined interfaces and data contracts.