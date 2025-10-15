# Project Naming Conventions

## Overview

This document establishes clear naming conventions for files, directories, and assets in the Dungeon Crawler Carl project to ensure consistency and maintainability.

## 📁 Directory Structure

```
Dungeon-Crawler-Carl/
├── 📂 data/                    # Game data and configuration files
│   ├── 📂 floors/             # Floor definitions (numbered by floor)
│   └── 📂 schemas/            # JSON schema files for validation
├── 📂 docs/                   # All project documentation
├── 📂 scripts/                # Godot script files (.gd)
├── 📂 scenes/                 # Godot scene files (.tscn)
├── 📂 ui/                     # User interface components
├── 📂 art/                    # Visual assets (sprites, tilesets)
├── 📂 audio/                  # Sound effects and music
├── 📂 mods/                   # User modification directory
└── 📂 .github/workflows/      # CI/CD configuration
```

## 🗂️ File Naming Conventions

### Data Files (`data/`)

**Core Game Data:**
- `config.json` - Main game configuration
- `player.json` - Player starting stats and progression
- `enemies.json` - Enemy definitions (structured format)
- `bosses.json` - Boss encounter definitions
- `items.json` - Items, weapons, armor, and consumables
- `skills.json` - Player abilities and skills
- `companions.json` - Companion definitions
- `events.json` - Game events and interactions

**Specialized Data:**
- `event_probabilities.json` - Event spawn rates and weights
- `puzzle_riddles.json` - Riddle content for puzzle rooms
- `example_enemy.json` - Template/example for modding

**Legacy/Backup Files:**
- `*_legacy.json` - Previous format versions (kept for compatibility)

**Floor Data:**
- `floors/01_intro.json` - Tutorial/introduction floor
- `floors/02_floor.json` through `floors/17_floor.json` - Regular floors
- `floors/18_final.json` - Final boss floor

**Schema Files:**
- `schemas/enemies.json` - Enemy data validation schema
- `schemas/bosses.json` - Boss data validation schema  
- `schemas/floors.json` - Floor data validation schema

### Documentation Files (`docs/`)

**Core Documentation:**
- `README.md` - Documentation index and navigation
- `MIGRATION_GUIDE.md` - JSON format migration information

**Feature Documentation:**
- `FEATURES_OVERVIEW.md` - Complete feature guide
- `STORY_SYSTEMS.md` - Narrative features and lore systems
- `REPLAYABILITY_FEATURES.md` - New Game Plus and replay mechanics
- `INTERFACE_DESIGN.md` - UI/UX enhancements and design

**Technical Documentation:**
- `TECHNICAL_ARCHITECTURE.md` - System integration and interactions
- `SYSTEM_ARCHITECTURE.md` - Code structure and design patterns
- `ARCHITECTURE_IMPROVEMENTS.md` - Recent code quality improvements

**Development Documentation:**
- `DEVELOPMENT_ROADMAP.md` - Development timeline and milestones
- `QUALITY_ASSURANCE.md` - Testing status and validation results
- `NAMING_CONVENTIONS.md` - This file - naming standards

**Developer Notes:**
- `WARP_DEVELOPER_NOTES.md` - Warp terminal integration notes
- `MIGRATION_NOTES.txt` - Historical migration information

**Future Documentation (Planned):**
- `GAMEPLAY_GUIDE.md` - How to play the game
- `DEVELOPMENT_SETUP.md` - Environment setup for contributors
- `CONTRIBUTING.md` - Contribution guidelines
- `CODE_STYLE.md` - Coding standards

### Script Files (`scripts/`)

**Core Systems:**
- `Config.gd` - Configuration management
- `Save.gd` - Save/load system  
- `Audio.gd` - Basic audio management
- `ModLoader.gd` - JSON data loading with mod support

**Game Systems:**
- `Dungeon.gd` - Main game controller
- `Player.gd` - Player character and movement
- `Combat.gd` - Turn-based combat system
- `Inventory.gd` - Item management
- `Shop.gd` - Merchant interactions

**Utility Systems:**
- `GameConstants.gd` - Centralized constants
- `DataSchemas.gd` - Data validation and schemas
- `EventBus.gd` - Event communication system
- `DebugConsole.gd` - Development debugging tools

**Generation Systems:**
- `FloorGenerator.gd` - Procedural floor creation
- `PixelArtManager.gd` - Pixel art asset management

**Enhanced Features:**
- `EnhancedAudio.gd` - Advanced audio system
- `EnhancedHUD.gd` - Enhanced user interface
- `ResponsiveUI.gd` - Adaptive UI scaling
- `UITheme.gd` - Visual theming system

**Story Systems:**
- `StoryProgression.gd` - Narrative progression
- `FactionSystem.gd` - Reputation and factions
- `ApocalypseBackstory.gd` - Lore and world-building
- `AIOverlords.gd` - AI commentary system

**Game Features:**
- `GameModes.gd` - Difficulty and game modes
- `GameModeUI.gd` - Game mode selection interface
- `Achievements.gd` - Achievement system
- `Tutorial.gd` - New player tutorial
- `Settings.gd` - Player preferences

**Supporting Systems:**
- `PerformanceOptimizer.gd` - Performance monitoring
- `VisualEffects.gd` - Visual effect management
- `CameraShake.gd` - Screen shake effects
- `TestFramework.gd` - Testing utilities

### Scene Files (`scenes/`)

**Core Scenes:**
- `Main.tscn` - Entry point and main menu
- `DungeonRoot.tscn` - Primary gameplay scene
- `Menu.tscn` - Main menu interface
- `Player.tscn` - Player character scene
- `Scoreboard.tscn` - High score display

### UI Files (`ui/`)

- `HUD.tscn` - Heads-up display scene
- `HUD.gd` - HUD logic and management

## 🏷️ Naming Pattern Rules

### General Rules

1. **Descriptive Names**: Files should clearly indicate their purpose
2. **Consistent Casing**: Use `PascalCase` for Godot scripts, `snake_case` for data files
3. **No Abbreviations**: Use full words unless commonly understood (`UI`, `HUD`, `AI`)
4. **Logical Grouping**: Related files should have similar prefixes when appropriate

### Specific Patterns

**Documentation Files:**
- Use `SCREAMING_SNAKE_CASE.md` for documentation
- Start with the primary subject: `FEATURES_OVERVIEW.md` not `OVERVIEW_FEATURES.md`
- Be specific: `STORY_SYSTEMS.md` not `NARRATIVE.md`

**Data Files:**
- Use `snake_case.json` for data files
- Pluralize collections: `enemies.json`, `items.json`, `skills.json`
- Use descriptive adjectives: `puzzle_riddles.json` not just `riddles.json`

**Script Files:**
- Use `PascalCase.gd` following Godot conventions
- System names should be nouns: `Combat.gd`, `Inventory.gd`
- Enhanced versions: `EnhancedAudio.gd`, `EnhancedHUD.gd`

**Scene Files:**
- Use `PascalCase.tscn` following Godot conventions
- Descriptive names: `DungeonRoot.tscn` not just `Dungeon.tscn`

## 🚫 Avoid These Patterns

**Confusing Names:**
- ❌ `core_*.json` - What makes it "core"?
- ❌ `enemy.json` - Singular when it should be plural
- ❌ `events_extended.json` - What's "extended" about it?
- ❌ `IMPROVEMENTS.md` - Too generic, what kind of improvements?

**Abbreviations:**
- ❌ `UI_UX_ENHANCEMENTS.md` - Use full words
- ✅ `INTERFACE_DESIGN.md` - Clear and descriptive

**Version Suffixes:**
- ❌ `enemies_new.json` - Use proper versioning instead
- ❌ `events_v2.json` - Keep version history in git, not filenames

**Generic Names:**
- ❌ `data.json` - What kind of data?
- ❌ `utils.gd` - What utilities?
- ❌ `manager.gd` - Manager of what?

## 📋 File Organization Checklist

When adding new files, ensure they follow these guidelines:

### Documentation
- [ ] Is it in the `docs/` directory?
- [ ] Does the filename clearly indicate its purpose?
- [ ] Is it referenced in `docs/README.md`?
- [ ] Does it follow the `DESCRIPTIVE_NAME.md` pattern?

### Data Files
- [ ] Is it in the appropriate `data/` subdirectory?
- [ ] Does it use `snake_case.json` naming?
- [ ] Does it include `$schema` and `version` fields if using new format?
- [ ] Is there a corresponding schema file if needed?

### Script Files
- [ ] Does it use `PascalCase.gd` naming?
- [ ] Is the class name descriptive and specific?
- [ ] Is it properly documented with comments?
- [ ] Does it follow the established architectural patterns?

### Scene Files
- [ ] Does it use `PascalCase.tscn` naming?
- [ ] Is the scene name descriptive of its purpose?
- [ ] Is it in the appropriate directory?

## 🔄 Migration from Old Names

When renaming existing files:

1. **Update all references** in code and documentation
2. **Keep legacy files temporarily** with clear suffixes (`_legacy`)
3. **Update documentation links** immediately
4. **Test thoroughly** to ensure no broken references
5. **Document the change** in migration notes

## 📝 Examples

### Good Naming Examples

```
✅ docs/FEATURES_OVERVIEW.md          - Clear purpose, proper location
✅ data/puzzle_riddles.json          - Specific content type
✅ scripts/EnhancedAudio.gd          - Clear enhancement of Audio system
✅ data/floors/01_intro.json         - Numbered and descriptive
✅ docs/TECHNICAL_ARCHITECTURE.md   - Specific documentation type
```

### Bad Naming Examples

```
❌ ENHANCED_IMPROVEMENTS.md          - Root location, vague name
❌ data/core_enemies.json           - Unclear what "core" means
❌ data/events_extended.json        - Vague "extended" qualifier
❌ transferFrom.txt                 - Unclear purpose and location
❌ WARP.md                         - Unclear purpose, root location
```

## 🎯 Future Considerations

- **Internationalization**: Consider language codes for future translations
- **Asset Organization**: Establish patterns for sprites, sounds, etc.
- **Mod Compatibility**: Ensure naming supports user modifications
- **Version Management**: Plan for future format evolution

This naming convention guide should be updated as the project evolves and new patterns emerge. Consistency is key to maintaining a professional and maintainable codebase.