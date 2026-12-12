extends Node2D

@onready var area_2d: Area2D = $Area2D

func _on_area_2d_area_entered(area) -> void:
	if area.is_in_group("player"):
		var parent = area.get_parent()
		parent.hit(5)
		var kbdir = global_position.direction_to(parent.global_position)
		parent.get_knockback(kbdir, 500)
