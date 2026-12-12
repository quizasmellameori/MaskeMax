extends TextureProgressBar

@onready var max: CharacterBody2D = $"../../max"

func _process(delta: float) -> void:
	value = Hitstop.health
