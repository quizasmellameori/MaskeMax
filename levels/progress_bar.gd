extends ProgressBar

@onready var max: CharacterBody2D = $"../../max"

func _ready() -> void:
	max.hpchange.connect(aaa)
	aaa()

func aaa() -> void:
	value = max.health * 100 / 100
