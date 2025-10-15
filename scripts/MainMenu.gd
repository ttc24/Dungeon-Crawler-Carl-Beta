extends Control
class_name MainMenu

## Enhanced main menu with New Game Plus and game mode integration

const SaveAutoload = preload("res://scripts/Save.gd")

@onready var new_button: Button = $VBox/NewButton
@onready var continue_button: Button = $VBox/ContinueButton
@onready var scores_button: Button = $VBox/ScoresButton
@onready var vbox: VBoxContainer = $VBox

var game_modes: GameModes
var game_mode_ui: GameModeUI
var ng_plus_button: Button
var modes_button: Button

func _ready() -> void:
    # Initialize enhanced systems
    game_modes = GameModes.new()
    add_child(game_modes)
    
    # Setup existing buttons
    new_button.pressed.connect(_on_new)
    continue_button.pressed.connect(_on_continue)
    scores_button.pressed.connect(_on_scores)
    continue_button.disabled = not FileAccess.file_exists(SaveAutoload.SAVE_FILE)
    
    # Add enhanced menu options
    setup_enhanced_ui()

func _on_new() -> void:
    SaveAutoload.clear_run()
    Config.setup_rng()
    var d := preload("res://scenes/DungeonRoot.tscn").instantiate()
    get_parent().add_child(d)
    queue_free()

func _on_continue() -> void:
    Config.setup_rng()
    var d := preload("res://scenes/DungeonRoot.tscn").instantiate()
    get_parent().add_child(d)
    queue_free()

func _on_scores() -> void:
    var board := preload("res://scenes/Scoreboard.tscn").instantiate()
    get_parent().add_child(board)
    queue_free()

func setup_enhanced_ui() -> void:
    # Add New Game Plus button if unlocked
    if game_modes.new_game_plus_unlocked:
        ng_plus_button = Button.new()
        ng_plus_button.text = "⭐ New Game Plus"
        ng_plus_button.modulate = Color.GOLD
        ng_plus_button.pressed.connect(_on_new_game_plus)
        # Insert after continue button
        var continue_idx := vbox.get_children().find(continue_button)
        vbox.add_child(ng_plus_button)
        vbox.move_child(ng_plus_button, continue_idx + 1)
    
    # Add Game Modes button
    modes_button = Button.new()
    modes_button.text = "Game Modes & Difficulty"
    modes_button.pressed.connect(_on_game_modes)
    # Insert before scores button
    var scores_idx := vbox.get_children().find(scores_button)
    vbox.add_child(modes_button)
    vbox.move_child(modes_button, scores_idx)
    
    # Show unlock notifications
    check_for_notifications()

func check_for_notifications() -> void:
    # Check if New Game Plus was recently unlocked
    if game_modes.new_game_plus_unlocked and not _has_seen_ng_plus():
        show_ng_plus_notification()

func _has_seen_ng_plus() -> bool:
    # Simple check - in a real implementation you might save this
    return false

func show_ng_plus_notification() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "New Game Plus Unlocked!"
    dialog.dialog_text = "🎉 Congratulations! \n\nNew Game Plus is now available! \nStart a new adventure with enhanced stats and carried-over progress.\n\nAccess New Game Plus from the main menu."
    add_child(dialog)
    dialog.popup_centered()

func _on_new_game_plus() -> void:
    if not game_modes.new_game_plus_unlocked:
        var dialog := AcceptDialog.new()
        dialog.title = "New Game Plus Locked"
        dialog.dialog_text = "Complete the game at least once to unlock New Game Plus!"
        add_child(dialog)
        dialog.popup_centered()
        return
    
    show_ng_plus_confirmation()

func show_ng_plus_confirmation() -> void:
    var dialog := ConfirmationDialog.new()
    dialog.title = "Start New Game Plus"
    
    var features := game_modes.new_game_plus_features
    var bonuses := features["bonuses"]
    var ng_count := max(1, game_modes.ng_plus_completions + 1)
    
    var text := "Start New Game Plus run #%d?\n\n" % ng_count
    text += "Benefits:\n"
    text += "• Start at level %d\n" % (bonuses["starting_level"] * ng_count)
    text += "• +%d to all base stats\n" % (bonuses["bonus_stats"] * ng_count)
    text += "• %d%% gold carried over\n" % (features["carry_over"]["gold"] * 100)
    text += "• +%d%% rare item chance\n" % (bonuses["rare_item_chance"] * ng_count * 100)
    text += "• Better merchant prices\n"
    text += "• Access to secret content\n"
    
    dialog.dialog_text = text
    dialog.confirmed.connect(_start_new_game_plus)
    add_child(dialog)
    dialog.popup_centered()

func _start_new_game_plus() -> void:
    if game_modes.start_new_game_plus():
        print("Starting New Game Plus...")
        Config.setup_rng()
        var d := preload("res://scenes/DungeonRoot.tscn").instantiate()
        get_parent().add_child(d)
        queue_free()
    else:
        var dialog := AcceptDialog.new()
        dialog.title = "Error"
        dialog.dialog_text = "Failed to start New Game Plus. Please try again."
        add_child(dialog)
        dialog.popup_centered()

func _on_game_modes() -> void:
    if game_mode_ui:
        game_mode_ui.queue_free()
    
    game_mode_ui = GameModeUI.new()
    game_mode_ui.mode_selected.connect(_on_mode_selected)
    game_mode_ui.ui_closed.connect(_on_mode_ui_closed)
    add_child(game_mode_ui)

func _on_mode_selected(game_mode: String, difficulty: String, is_new_game_plus: bool) -> void:
    print("Selected mode: %s, difficulty: %s, NG+: %s" % [game_mode, difficulty, is_new_game_plus])
    
    # Apply the selected mode settings
    if not game_modes.set_difficulty_mode(difficulty):
        print("Failed to set difficulty mode!")
        return
    
    if game_mode != "normal":
        if not game_modes.set_special_mode(game_mode):
            print("Failed to set special mode!")
            return
    
    # Start the game with selected settings
    if is_new_game_plus:
        if game_modes.start_new_game_plus():
            _start_game()
        else:
            print("Failed to start New Game Plus!")
    else:
        SaveAutoload.clear_run()
        _start_game()

func _start_game() -> void:
    Config.setup_rng()
    var d := preload("res://scenes/DungeonRoot.tscn").instantiate()
    get_parent().add_child(d)
    queue_free()

func _on_mode_ui_closed() -> void:
    if game_mode_ui:
        game_mode_ui.queue_free()
        game_mode_ui = null
