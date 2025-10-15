extends Camera2D

@export var max_offset := Vector2(16, 16)
@export var max_rotation := 0.05
@export var decay := 1.0

var trauma := 0.0

func add_trauma(t: float) -> void:
    trauma = clamp(trauma + t, 0.0, 1.0)

func _process(delta: float) -> void:
    if trauma > 0.0:
        trauma = max(trauma - decay * delta, 0.0)
        var amount := trauma * trauma
        offset = Vector2(
            Config.instance.rng.randf_range(-1.0, 1.0) * max_offset.x,
            Config.instance.rng.randf_range(-1.0, 1.0) * max_offset.y
        ) * amount
        rotation = Config.instance.rng.randf_range(-1.0, 1.0) * max_rotation * amount
    else:
        offset = Vector2.ZERO
        rotation = 0.0
