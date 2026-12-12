extends TextureProgressBar

@onready var damage: CharacterBody2D = %damage

func _process(delta: float) -> void:
	value = damage.hp
