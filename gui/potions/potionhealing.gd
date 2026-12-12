extends Control

@onready var texture: TextureRect = $TextureRect
@onready var vfx: GPUParticles2D = $GPUParticles2D
@onready var max = get_tree().get_first_node_in_group("player")

func _on_mouse_entered() -> void:
	var tween = create_tween()
	vfx.emitting = true
	tween.tween_property(texture, "scale", Vector2(1.5, 1.5), 0.2).set_trans(Tween.TRANS_SINE)

func _on_mouse_exited() -> void:
	var tween = create_tween()
	vfx.emitting = false
	tween.tween_property(texture, "scale", Vector2(1, 1), 0.2).set_trans(Tween.TRANS_SINE)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Hitstop.recuperation = 10
		for node in get_tree().get_nodes_in_group("potions"):
			node.queue_free()
