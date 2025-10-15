extends CanvasLayer

signal retire

@onready var hp_label: Label = $HPLabel
@onready var hp_bar: ProgressBar = $HPBar
@onready var boss_label: Label = $BossHPLabel
@onready var boss_bar: ProgressBar = $BossHPBar
@onready var floor_label: Label = $FloorLabel
@onready var inventory_label: Label = $InventoryLabel
@onready var log_box: RichTextLabel = $Log
@onready var retire_button: Button = $RetireButton

func _ready() -> void:
    retire_button.pressed.connect(_on_retire_pressed)
    hide_boss()

func update_hp(current: int, max_hp: int = 0) -> void:
    if max_hp <= 0:
        max_hp = current
    hp_label.text = "HP: %d/%d" % [current, max_hp]
    hp_bar.max_value = max_hp
    hp_bar.value = current

func update_floor(floor: int) -> void:
    floor_label.text = "Floor: %d" % floor

func update_inventory(inventory: Array) -> void:
    var item_names := []
    for item in inventory:
        if typeof(item) == TYPE_DICTIONARY:
            item_names.append(item.get("name", "Unknown"))
        else:
            item_names.append(str(item))
    
    var text := ", ".join(item_names)
    inventory_label.text = "Inventory (%d/20): %s" % [inventory.size(), text]

func append_log(line: String) -> void:
    log_box.append_text(line + "\n")

func show_boss(name: String, hp: int) -> void:
    boss_label.text = "%s HP" % name
    boss_bar.max_value = hp
    boss_bar.value = hp
    boss_label.visible = true
    boss_bar.visible = true

func hide_boss() -> void:
    boss_label.visible = false
    boss_bar.visible = false

func show_log(lines: Array) -> void:
    log_box.text = ""
    for line in lines:
        append_log(line)

func play_sound(name: String) -> void:
    # Placeholder hook for triggering UI sound effects.
    print("Sound:", name)

func _on_retire_pressed() -> void:
    emit_signal("retire")
