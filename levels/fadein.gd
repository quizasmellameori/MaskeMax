extends Area2D

@export var strong: PackedScene

func _on_area_entered(area: Area2D) -> void:
	Fadeinout.fadein()
	print("work")
	await get_tree().create_timer(0.75).timeout
	print("work")
	get_tree().change_scene_to_packed(strong)
