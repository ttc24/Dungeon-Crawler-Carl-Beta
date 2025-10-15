# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

Dungeon Crawler Carl is a turn-based dungeon crawler game built with Godot 4.x. It features a roguelike gameplay loop where players explore procedurally generated dungeons, engage in turn-based combat, and progress through 18 floors with increasing difficulty.

## Essential Commands

### Development Setup
```powershell
# Download and install Godot 4.x from https://godotengine.org/download
# Or use package managers:
sudo snap install godot4 --classic  # Linux
flatpak install flathub org.godotengine.Godot  # Linux
```

### Running the Game
```powershell
# From Godot Editor - Open project and press ▶ (F5)
# Or via command line:
godot --headless --path . 
```

### Engine Validation
```powershell
# Run syntax and project validation (used in CI)
godot --headless --path . --check-only
```

### Building/Exporting
Open the project in Godot Editor and use Project → Export to build for target platforms.

## Architecture Overview

### Core Systems Architecture
This project follows a singleton-based architecture with several autoloaded systems:

**Autoload Singletons (project.godot)**:
- `Config` - Global configuration and RNG management
- `Save` - Persistent save state and scoring system  
- `Audio` - Audio management system
- `ModLoader` - Data-driven content loading with mod support

### Data-Driven Design
The game uses a heavily data-driven approach where gameplay content is defined in JSON files under `/data/`:

**Core Data Files**:
- `config.json` - Game balance, multipliers, screen dimensions
- `enemies.json` - Enemy stats, AI behavior, abilities  
- `items.json` - Weapons, armor, consumables with shop/rare categories
- `bosses.json` - Boss encounters with enhanced stats
- `floors/` - Per-floor layout definitions and boss room locations
- `player.json` - Player starting stats and progression

**Modding System**:
- Files in `/mods/` directory override corresponding `/data/` files
- Dictionary merging for configuration overrides
- Array concatenation for content additions

### Scene Structure
- `Main.tscn` - Entry point and main menu
- `DungeonRoot.tscn` - Primary gameplay scene containing:
  - Dungeon generation and fog of war systems
  - Player movement with grid-based positioning
  - Combat orchestration and enemy spawning
  - HUD and UI management

### Combat System
Combat uses a deterministic turn-based approach implemented in `Combat.gd`:
- Alternating player/enemy turns until one reaches 0 HP
- Damage calculation: `attack - defense` (minimum 0)
- XP and loot distribution upon enemy defeat
- Boss encounters triggered by room positioning

### Save System Architecture
- **Runtime State**: Current floor, player stats, RNG state preservation
- **Persistent Scoring**: High score tracking across runs
- **Configuration Persistence**: Multipliers and gameplay settings maintained across sessions

## Key Development Patterns

### Floor Progression Logic
Each floor loads from `floors/{N}_floor.json` with special cases:
- Floor 1: `01_intro.json` (tutorial/starting layout)
- Floor 18: `18_final.json` (final boss encounter)
- Boss rooms defined per-floor with coordinate specifications

### RNG State Management  
The `Config` singleton maintains deterministic RNG state that persists across save/load cycles, enabling consistent gameplay experiences and preventing save-scumming.

### Event-Driven Player Movement
Player movement triggers cascading systems:
1. Room position updates
2. Fog of war recalculation
3. Encounter probability rolls (20% base chance)
4. Boss fight initiation checks
5. Floor exit detection

### Pixel Art Configuration
The project is configured for pixel-perfect rendering:
- Texture filtering: Nearest neighbor
- 2D transform snapping: Enabled
- Integer scaling mode for consistent pixel ratios

## File Organization
- `/scripts/` - Core game logic and systems
- `/scenes/` - Godot scene files (.tscn)
- `/data/` - JSON configuration and content files
- `/mods/` - User modification directory
- `/art/` - Sprites and tileset resources
- `/ui/` - User interface components
- `/audio/` - Sound effects and music
- `/.github/workflows/` - CI pipeline for automated validation

## CI/CD Pipeline
The GitHub Actions workflow validates:
- Godot project integrity via `--check-only` flag
- Automated Godot installation and setup
- Cross-platform compatibility testing

When working on this codebase, remember that the game's content and balance are highly data-driven, so gameplay changes often require JSON modifications rather than code changes.