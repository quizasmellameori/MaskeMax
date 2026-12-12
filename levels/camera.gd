extends Camera2D


var shake: float = 0

func shake_camera(strengh) -> void:
	shake = strengh


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if shake > 0:
		shake = lerp(shake, 0.0, 10 * delta)
		offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
