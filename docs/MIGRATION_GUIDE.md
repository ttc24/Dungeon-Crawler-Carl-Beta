# Migration Guide - JSON Format Updates

## Overview

The Dungeon Crawler Carl project has been updated to use a new, more structured JSON format for data files. The game now supports both the legacy format and the new structured format with automatic fallback.

## What Changed

### ✅ Completed Migrations

The following data files have been migrated to the new structured format:

- `data/config.json` - Reorganized into logical sections
- `data/skills.json` - Added descriptions, types, and unlock requirements  
- `data/events.json` - Expanded with detailed event definitions
- `data/companions.json` - Enhanced with detailed stats and abilities
- `data/enemies.json` - Complete restructure with better organization
- `data/bosses.json` - Enhanced boss definitions with floor assignments
- `data/floors.json` - Comprehensive floor configurations

### 🔄 Backward Compatibility

Your existing data files have been preserved as:
- `data/enemies_legacy.json`
- `data/bosses_legacy.json` 
- `data/floors_legacy.json`

The game will automatically detect and use the appropriate format.

## New Format Benefits

### 1. **Schema Validation**
- All new files include `$schema` and `version` fields
- Automatic validation prevents data corruption
- Better error messages for debugging

### 2. **Better Organization**
- Logical grouping of related settings
- Clear hierarchical structure
- Comprehensive documentation within files

### 3. **Enhanced Data**
- More descriptive enemy and boss information
- Better floor configuration options
- Expanded item and skill systems

## Format Comparison

### Enemies - Old vs New

**Legacy Format:**
```json
[
  {
    "name": "Goblin",
    "stats": [50, 80, 7, 14, 2],
    "ai": {"aggressive": 3, "defensive": 1},
    "traits": [],
    "ability": ""
  }
]
```

**New Structured Format:**
```json
{
  "$schema": "../schemas/enemies.json",
  "version": "1.0.0", 
  "enemies": [
    {
      "name": "Goblin",
      "description": "Small, green-skinned humanoids that attack in groups",
      "rarity": "common",
      "difficulty": 1,
      "stats": {
        "hp_min": 50,
        "hp_max": 80,
        "attack_min": 7,
        "attack_max": 14,
        "defense": 2
      },
      "ai_behavior": {
        "aggressive": 3,
        "defensive": 1,
        "unpredictable": 1
      },
      "traits": ["pack_hunter", "cowardly"],
      "abilities": ["group_attack"]
    }
  ]
}
```

### Config - Old vs New

**Legacy Format:**
```json
{
  "enemy_hp_mult": 1.2,
  "enemy_dmg_mult": 1.1,
  "trap_chance": 0.12,
  "critical_hit_chance": 0.12
}
```

**New Structured Format:**
```json
{
  "gameplay_balance": {
    "enemy_hp_mult": 1.2,
    "enemy_dmg_mult": 1.1,
    "critical_hit_chance": 0.12
  },
  "dungeon_mechanics": {
    "trap_chance": 0.12
  }
}
```

## Code Changes

### ModLoader Updates
- Automatic detection of structured vs legacy formats
- Schema validation for new formats
- Seamless conversion to legacy format for game compatibility
- Comprehensive error handling and fallback

### Dungeon System Updates  
- Consistent use of ModLoader for all data files
- Removed hardcoded JSON loading
- Better error handling and validation
- Support for both old and new formats

## Migration Process

The migration was designed to be **non-breaking**:

1. **Backup Creation**: Legacy files preserved with `_legacy.json` suffix
2. **Automatic Detection**: Game detects format automatically
3. **Schema Validation**: New formats validated before use
4. **Graceful Fallback**: Falls back to legacy format if new format fails

## For Developers

### Working with New Format

```gdscript
# ModLoader automatically handles format detection
var enemies = ModLoader.load_json("enemies.json")
var bosses = ModLoader.load_json("bosses.json")
var floors = ModLoader.load_json("floors.json")

# Schema validation (optional)
if DataSchemas.validate_json_schema(data, "enemies"):
    print("Valid enemies data")
```

### Creating New Data Files

1. **Include Required Headers:**
   ```json
   {
     "$schema": "../schemas/your_file.json",
     "version": "1.0.0",
     "description": "Description of this file"
   }
   ```

2. **Use Structured Data:**
   - Group related fields logically
   - Include descriptions for clarity
   - Use consistent naming conventions

3. **Validate Schema:**
   ```gdscript
   DataSchemas.validate_json_schema(your_data, "file_type")
   ```

## For Modders

### Modding Compatibility

Both formats are supported for modding:

**Legacy Mod (still works):**
```json
// mods/enemies.json
[
  {"name": "Custom Enemy", "stats": [100, 10, 5, 2]}
]
```

**New Format Mod (recommended):**
```json
// mods/enemies.json  
{
  "version": "1.0.0",
  "enemies": [
    {
      "name": "Custom Enemy",
      "description": "My custom enemy",
      "stats": {
        "hp_min": 100,
        "hp_max": 120,
        "attack_min": 10,
        "attack_max": 15,
        "defense": 2
      }
    }
  ]
}
```

### Mod Creation Tips

1. **Use New Format**: Better validation and error messages
2. **Include Descriptions**: Makes mods more user-friendly  
3. **Test Both Formats**: Ensure compatibility
4. **Follow Schema**: Use the schema files for reference

## Schema Documentation

JSON schemas are available in `data/schemas/` for:
- `enemies.json` - Enemy definition schema
- `bosses.json` - Boss definition schema  
- `floors.json` - Floor configuration schema

## Troubleshooting

### Common Issues

1. **"Schema validation failed"**
   - Check for required fields
   - Verify data types match schema
   - Use legacy format as fallback

2. **"Failed to parse new format"**
   - Validate JSON syntax
   - Check file encoding (should be UTF-8)
   - Ensure proper structure

3. **Game not loading data**
   - Check console output for errors
   - Verify file paths are correct
   - Try legacy format files

### Getting Help

- Check `TESTING_REPORT.md` for validation status
- Review console output for error messages
- Compare with working example files
- Use legacy format files as reference

## Benefits Summary

- ✅ **Better Organization**: Logical grouping and clear structure
- ✅ **Validation**: Automatic schema validation prevents errors  
- ✅ **Documentation**: Self-documenting files with descriptions
- ✅ **Backward Compatible**: Existing files and mods still work
- ✅ **Error Handling**: Better error messages and graceful fallbacks
- ✅ **Future Proof**: Extensible format for new features

The new format provides a solid foundation for continued development while maintaining full compatibility with existing content.