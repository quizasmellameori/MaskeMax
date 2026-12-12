extends Label

var idk = true
var target_y = 500.0

func _ready() -> void:
	position.y += 200

func _process(delta: float) -> void:
	if idk:
		position.y = lerp(position.y, 500.0, 0.1)
	else:
		position.y = lerp(position.y, 900.0, 0.01)

	if position.y - target_y < 0.5:
		await get_tree().create_timer(5).timeout
		idk = false
