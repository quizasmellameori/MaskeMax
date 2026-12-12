extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func fadein() -> void:
	animation_player.play("fadain")

func fadeout() -> void:
	animation_player.play("fadaout")
