extends Control

const SaveAutoload = preload("res://scripts/Save.gd")

@onready var list: VBoxContainer = $VBox/ScoreList
@onready var back_button: Button = $VBox/BackButton

func _ready() -> void:
    back_button.pressed.connect(_on_back)
    var scores: Array = SaveAutoload.get_scores()
    scores.sort_custom(func(a, b): return int(b.get("floor", 0)) < int(a.get("floor", 0)))
    for entry in scores:
        var label := Label.new()
        label.text = "Floor %d" % int(entry.get("floor", 0))
        list.add_child(label)

func _on_back() -> void:
    var menu := preload("res://scenes/Menu.tscn").instantiate()
    get_parent().add_child(menu)
    queue_free()
