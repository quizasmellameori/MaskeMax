extends VideoStreamPlayer

@export var strong: PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play()


# Called every frame. 'delta' is the elapsed time since the previous frame.

func _on_finished() -> void:
	get_tree().change_scene_to_packed(strong)
