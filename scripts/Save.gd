extends Node
class_name SaveAutoload

const SAVE_FILE := "user://savegame.json"
const SCORES_FILE := "user://scores.json"
const SAVE_VERSION := 1
const MAX_BACKUP_COUNT := 3

static var save_errors: Array[String] = []
static var last_save_successful := true

static func save_run(state: Dictionary) -> bool:
    """Save run state with error handling and validation"""
    save_errors.clear()
    last_save_successful = false
    
    # Validate input
    if state.is_empty():
        save_errors.append("Cannot save empty state")
        push_error("Save failed: empty state data")
        return false
    
    # Validate critical fields
    if not _validate_save_state(state):
        return false
    
    # Create backup of existing save
    if FileAccess.file_exists(SAVE_FILE):
        _create_save_backup()
    
    # Prepare save data with metadata
    var data := {
        "version": SAVE_VERSION,
        "state": state,
        "timestamp": Time.get_unix_time_from_system(),
        "game_version": "1.0.0"
    }
    
    # Attempt to write save file
    var file := FileAccess.open(SAVE_FILE, FileAccess.WRITE)
    if not file:
        save_errors.append("Failed to open save file for writing")
        push_error("Could not create save file: %s" % SAVE_FILE)
        return false
    
    var json_string := JSON.stringify(data, "\t")
    file.store_string(json_string)
    file.close()
    
    # Verify the save was written correctly
    if not _verify_save_integrity():
        save_errors.append("Save verification failed")
        push_error("Save file verification failed")
        return false
    
    last_save_successful = true
    print("Game saved successfully")
    return true

static func _validate_save_state(state: Dictionary) -> bool:
    """Validate that save state contains required data"""
    var required_keys := ["floor", "player"]
    
    for key in required_keys:
        if not state.has(key):
            save_errors.append("Missing required save key: %s" % key)
            push_error("Save validation failed: missing %s" % key)
            return false
    
    # Validate floor number
    var floor = state.get("floor", 0)
    if typeof(floor) != TYPE_INT or floor < 1 or floor > 1000:
        save_errors.append("Invalid floor number: %s" % floor)
        return false
    
    # Validate player data
    var player = state.get("player", {})
    if typeof(player) != TYPE_DICTIONARY:
        save_errors.append("Player data must be a dictionary")
        return false
    
    return true

static func _create_save_backup() -> void:
    """Create backup of existing save file"""
    # Rotate existing backups
    for i in range(MAX_BACKUP_COUNT - 1, 0, -1):
        var old_backup := SAVE_FILE + ".backup%d" % i
        var new_backup := SAVE_FILE + ".backup%d" % (i + 1)
        
        if FileAccess.file_exists(old_backup):
            DirAccess.rename_absolute(old_backup, new_backup)
    
    # Create new backup
    var backup_path := SAVE_FILE + ".backup1"
    DirAccess.copy_absolute(SAVE_FILE, backup_path)

static func _verify_save_integrity() -> bool:
    """Verify that the save file can be loaded"""
    var test_load := load_run()
    return not test_load.is_empty()

static func load_run() -> Dictionary:
    """Load run state with error handling and backup recovery"""
    save_errors.clear()
    
    # Try to load main save file
    var result := _attempt_load_save(SAVE_FILE)
    if not result.is_empty():
        return result
    
    # If main save failed, try backups
    push_warning("Main save file failed, attempting backup recovery")
    for i in range(1, MAX_BACKUP_COUNT + 1):
        var backup_path := SAVE_FILE + ".backup%d" % i
        if FileAccess.file_exists(backup_path):
            print("Trying backup: %s" % backup_path)
            result = _attempt_load_save(backup_path)
            if not result.is_empty():
                print("Successfully loaded from backup %d" % i)
                # Restore the working backup as main save
                DirAccess.copy_absolute(backup_path, SAVE_FILE)
                return result
    
    # All load attempts failed
    save_errors.append("All save file load attempts failed")
    push_error("Could not load any save files")
    return {}

static func _attempt_load_save(file_path: String) -> Dictionary:
    """Attempt to load save from specific file path"""
    if not FileAccess.file_exists(file_path):
        return {}
    
    var file := FileAccess.open(file_path, FileAccess.READ)
    if not file:
        save_errors.append("Failed to open save file: %s" % file_path)
        return {}
    
    var json_text := file.get_as_text()
    file.close()
    
    if json_text.is_empty():
        save_errors.append("Save file is empty: %s" % file_path)
        return {}
    
    var parsed = JSON.parse_string(json_text)
    if typeof(parsed) != TYPE_DICTIONARY:
        save_errors.append("Invalid JSON in save file: %s" % file_path)
        return {}
    
    # Check version compatibility
    var file_version := int(parsed.get("version", 0))
    if file_version != SAVE_VERSION:
        save_errors.append("Save version mismatch: expected %d, got %d" % [SAVE_VERSION, file_version])
        # Could add version migration logic here in the future
        return {}
    
    var state = parsed.get("state", {})
    if typeof(state) != TYPE_DICTIONARY:
        save_errors.append("Invalid state data in save file: %s" % file_path)
        return {}
    
    # Basic validation of loaded state
    if not _validate_loaded_state(state):
        save_errors.append("Loaded state failed validation: %s" % file_path)
        return {}
    
    return state

static func _validate_loaded_state(state: Dictionary) -> bool:
    """Validate loaded state for basic consistency"""
    # Check for required fields
    if not state.has("floor") or not state.has("player"):
        return false
    
    # Validate floor number
    var floor = state.get("floor", 0)
    if typeof(floor) != TYPE_INT or floor < 1:
        return false
    
    # Validate player data exists
    var player = state.get("player", {})
    if typeof(player) != TYPE_DICTIONARY or player.is_empty():
        return false
    
    return true

static func record_score(entry: Dictionary) -> void:
    var scores: Array = []
    if FileAccess.file_exists(SCORES_FILE):
        var file := FileAccess.open(SCORES_FILE, FileAccess.READ)
        if file:
            var parsed = JSON.parse_string(file.get_as_text())
            if typeof(parsed) == TYPE_ARRAY:
                scores = parsed
            file.close()
    scores.append(entry)
    var file := FileAccess.open(SCORES_FILE, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(scores, "\t"))
        file.close()

static func get_scores() -> Array:
    if not FileAccess.file_exists(SCORES_FILE):
        return []
    var file := FileAccess.open(SCORES_FILE, FileAccess.READ)
    if file:
        var parsed = JSON.parse_string(file.get_as_text())
        file.close()
        if typeof(parsed) == TYPE_ARRAY:
            return parsed
    return []

static func clear_run() -> void:
    """Clear save file with error handling"""
    if FileAccess.file_exists(SAVE_FILE):
        if DirAccess.remove_absolute(SAVE_FILE) != OK:
            push_error("Failed to delete save file: %s" % SAVE_FILE)
            return
        print("Save file deleted successfully")
    
    # Clear backups as well
    _clear_save_backups()
    
    if Config.instance:
        Config.instance.hours_elapsed = 0

static func _clear_save_backups() -> void:
    """Clear all save backup files"""
    for i in range(1, MAX_BACKUP_COUNT + 1):
        var backup_path := SAVE_FILE + ".backup%d" % i
        if FileAccess.file_exists(backup_path):
            DirAccess.remove_absolute(backup_path)

# Error reporting and utility methods
static func has_save_errors() -> bool:
    """Check if there were any save/load errors"""
    return not save_errors.is_empty()

static func get_save_error_report() -> String:
    """Get detailed save error report"""
    if save_errors.is_empty():
        return "No save errors"
    
    var report := "Save System Errors:\n"
    for i in range(save_errors.size()):
        report += "  %d. %s\n" % [i + 1, save_errors[i]]
    
    return report

static func get_save_info() -> Dictionary:
    """Get information about save file status"""
    var info := {
        "main_save_exists": FileAccess.file_exists(SAVE_FILE),
        "backup_count": 0,
        "last_save_successful": last_save_successful,
        "error_count": save_errors.size()
    }
    
    # Count existing backups
    for i in range(1, MAX_BACKUP_COUNT + 1):
        var backup_path := SAVE_FILE + ".backup%d" % i
        if FileAccess.file_exists(backup_path):
            info["backup_count"] += 1
    
    return info

static func repair_save_system() -> bool:
    """Attempt to repair save system issues"""
    print("Attempting save system repair...")
    
    # Clear error state
    save_errors.clear()
    
    # Check if we can write to user directory
    var test_file := "user://test_write.tmp"
    var file := FileAccess.open(test_file, FileAccess.WRITE)
    if not file:
        save_errors.append("Cannot write to user directory")
        return false
    
    file.store_string("test")
    file.close()
    DirAccess.remove_absolute(test_file)
    
    print("Save system repair completed")
    return true
