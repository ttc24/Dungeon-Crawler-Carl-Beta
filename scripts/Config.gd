extends Node
class_name ConfigAutoload

static var instance: ConfigAutoload
var _data: Dictionary = {}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var hours_elapsed: int = 0
var load_errors: Array[String] = []
var is_config_valid: bool = true

func _ready() -> void:
    instance = self
    _load_config_with_validation()
    setup_rng_with_error_handling()
    
    if not load_errors.is_empty():
        print("Config warnings: ", load_errors)
    
    if not is_config_valid:
        push_warning("Configuration has issues, some features may not work correctly")

func _load_config_with_validation() -> void:
    """Load configuration with comprehensive error handling and validation"""
    # Try user config first
    var user_path := "user://config.json"
    if FileAccess.file_exists(user_path):
        _load_config_file(user_path, "user")
    else:
        # Fall back to default config
        _load_default_config()
    
    # Validate loaded configuration
    _validate_config()
    
func _load_config_file(path: String, config_type: String) -> void:
    """Load configuration from a specific file"""
    var file := FileAccess.open(path, FileAccess.READ)
    if not file:
        load_errors.append("Failed to open %s config file: %s" % [config_type, path])
        _load_default_config()
        return
    
    var json_text := file.get_as_text()
    file.close()
    
    if json_text.is_empty():
        load_errors.append("%s config file is empty" % config_type)
        _load_default_config()
        return
    
    var parsed = JSON.parse_string(json_text)
    if typeof(parsed) != TYPE_DICTIONARY:
        load_errors.append("Invalid JSON in %s config file" % config_type)
        _load_default_config()
        return
    
    _data = parsed
    print("%s config loaded successfully" % config_type.capitalize())

func _load_default_config() -> void:
    """Load default configuration from ModLoader"""
    var parsed = ModLoader.load_json("config.json")
    if typeof(parsed) == TYPE_DICTIONARY:
        _data = parsed
        print("Default config loaded from ModLoader")
    else:
        load_errors.append("Failed to load default config, using hardcoded defaults")
        _data = _get_hardcoded_defaults()
        is_config_valid = false

func _get_hardcoded_defaults() -> Dictionary:
    """Get hardcoded default configuration as last resort"""
    return {
        "max_floors": 18,
        "screen_width": 15,
        "screen_height": 15,
        "enemy_hp_mult": 1.0,
        "enemy_dmg_mult": 1.0,
        "loot_mult": 1.0,
        "trap_chance": 0.12,
        "base_encounter_chance": 0.25
    }

func _validate_config() -> void:
    """Validate configuration values and fix common issues"""
    var validation_fixes := 0
    
    # Screen dimensions must be positive
    var screen_width := _data.get("screen_width", 15)
    if screen_width <= 0 or screen_width > 100:
        load_errors.append("Invalid screen_width (%d), using default (15)" % screen_width)
        _data["screen_width"] = 15
        validation_fixes += 1
    
    var screen_height := _data.get("screen_height", 15)
    if screen_height <= 0 or screen_height > 100:
        load_errors.append("Invalid screen_height (%d), using default (15)" % screen_height)
        _data["screen_height"] = 15
        validation_fixes += 1
    
    # Max floors must be reasonable
    var max_floors := _data.get("max_floors", 18)
    if max_floors <= 0 or max_floors > 1000:
        load_errors.append("Invalid max_floors (%d), using default (18)" % max_floors)
        _data["max_floors"] = 18
        validation_fixes += 1
    
    # Multipliers must be positive
    for key in ["enemy_hp_mult", "enemy_dmg_mult", "loot_mult"]:
        var value := float(_data.get(key, 1.0))
        if value <= 0.0 or value > 10.0:
            load_errors.append("Invalid %s (%.2f), using default (1.0)" % [key, value])
            _data[key] = 1.0
            validation_fixes += 1
    
    # Chance values must be between 0 and 1
    for key in ["trap_chance", "base_encounter_chance"]:
        var value := float(_data.get(key, 0.25))
        if value < 0.0 or value > 1.0:
            var default_val := 0.25 if key == "base_encounter_chance" else 0.12
            load_errors.append("Invalid %s (%.3f), using default (%.3f)" % [key, value, default_val])
            _data[key] = default_val
            validation_fixes += 1
    
    if validation_fixes > 0:
        print("Applied %d configuration fixes" % validation_fixes)

func setup_rng_with_error_handling() -> void:
    """Setup RNG with error handling for save file issues"""
    rng = RandomNumberGenerator.new()
    
    var saved: Dictionary = {}
    # Safely load save data
    try:
        saved = Save.load_run()
        if typeof(saved) != TYPE_DICTIONARY:
            saved = {}
            load_errors.append("Save file returned invalid data type")
    except:
        saved = {}
        load_errors.append("Failed to load save file for RNG setup")
    
    # Setup RNG state
    if saved.has("rng_state"):
        var rng_state = saved.get("rng_state")
        if typeof(rng_state) == TYPE_INT and rng_state > 0:
            rng.state = rng_state
            print("RNG state restored from save")
        else:
            load_errors.append("Invalid RNG state in save file")
            _setup_random_seed()
    else:
        _setup_random_seed()
    
    # Setup hours elapsed
    if saved.has("hours_elapsed"):
        var elapsed = saved.get("hours_elapsed")
        if typeof(elapsed) == TYPE_INT and elapsed >= 0:
            hours_elapsed = elapsed
        else:
            load_errors.append("Invalid hours_elapsed in save file")
            hours_elapsed = 0
    
    # Restore gameplay multipliers from save
    for key in ["enemy_hp_mult", "enemy_dmg_mult", "loot_mult"]:
        if saved.has(key):
            var value = saved.get(key)
            if typeof(value) in [TYPE_FLOAT, TYPE_INT] and value > 0:
                _data[key] = float(value)
            else:
                load_errors.append("Invalid %s in save file" % key)

func _setup_random_seed() -> void:
    """Setup a random seed for RNG"""
    var seed_value: int
    if _data.has("seed"):
        seed_value = int(_data.get("seed", 0))
        if seed_value <= 0:
            seed_value = int(Time.get_unix_time_from_system())
    else:
        seed_value = int(Time.get_unix_time_from_system())
    
    rng.seed = seed_value
    print("RNG initialized with seed: ", seed_value)

func _load_config() -> void:
    var path := "user://config.json"
    if FileAccess.file_exists(path):
        var file := FileAccess.open(path, FileAccess.READ)
        if file:
            var parsed = JSON.parse_string(file.get_as_text())
            if typeof(parsed) == TYPE_DICTIONARY:
                _data = parsed
            file.close()
    else:
        var parsed = ModLoader.load_json("config.json")
        if typeof(parsed) == TYPE_DICTIONARY:
            _data = parsed

func geti(key: String, default_value: int = 0) -> int:
    """Get integer value with type checking"""
    var value = _data.get(key, default_value)
    if typeof(value) == TYPE_INT:
        return value
    elif typeof(value) == TYPE_FLOAT:
        return int(value)
    else:
        push_warning("Config key '%s' has invalid type, using default" % key)
        return default_value

func getf(key: String, default_value: float = 0.0) -> float:
    """Get float value with type checking"""
    var value = _data.get(key, default_value)
    if typeof(value) in [TYPE_FLOAT, TYPE_INT]:
        return float(value)
    else:
        push_warning("Config key '%s' has invalid type, using default" % key)
        return default_value

func gets(key: String, default_value: String = "") -> String:
    """Get string value with type checking"""
    var value = _data.get(key, default_value)
    if typeof(value) == TYPE_STRING:
        return value
    else:
        push_warning("Config key '%s' has invalid type, using default" % key)
        return default_value

func getb(key: String, default_value: bool = false) -> bool:
    """Get boolean value with type checking"""
    var value = _data.get(key, default_value)
    if typeof(value) == TYPE_BOOL:
        return value
    else:
        push_warning("Config key '%s' has invalid type, using default" % key)
        return default_value

# Error reporting methods
func has_errors() -> bool:
    """Check if there were any configuration errors"""
    return not load_errors.is_empty() or not is_config_valid

func get_error_report() -> String:
    """Get detailed error report"""
    if load_errors.is_empty():
        return "No configuration errors"
    
    var report := "Configuration Issues:\n"
    for i in range(load_errors.size()):
        report += "  %d. %s\n" % [i + 1, load_errors[i]]
    
    if not is_config_valid:
        report += "\nConfiguration is marked as invalid - some features may not work."
    
    return report

func save_current_config() -> bool:
    """Save current configuration to user directory"""
    var user_path := "user://config.json"
    var file := FileAccess.open(user_path, FileAccess.WRITE)
    if not file:
        push_error("Failed to open config file for writing: %s" % user_path)
        return false
    
    file.store_string(JSON.stringify(_data, "\t"))
    file.close()
    print("Configuration saved to: %s" % user_path)
    return true

# Debug and validation methods
func validate_all_settings() -> Dictionary:
    """Validate all configuration settings and return detailed results"""
    var results := {
        "valid": true,
        "issues": [],
        "warnings": [],
        "fixes_applied": 0
    }
    
    # Re-run validation to get fresh results
    var old_errors_count := load_errors.size()
    _validate_config()
    results["fixes_applied"] = load_errors.size() - old_errors_count
    
    if not load_errors.is_empty():
        results["valid"] = false
        results["issues"] = load_errors.duplicate()
    
    return results

func print_debug_info() -> void:
    """Print detailed configuration debug information"""
    print("=== Configuration Debug Info ===")
    print("Config valid: ", is_config_valid)
    print("Error count: ", load_errors.size())
    print("RNG seed: ", rng.seed if rng else "Not initialized")
    print("Hours elapsed: ", hours_elapsed)
    print("\nCurrent config values:")
    for key in _data:
        print("  %s: %s" % [key, _data[key]])
    
    if not load_errors.is_empty():
        print("\nErrors/Warnings:")
        for error in load_errors:
            print("  - %s" % error)
