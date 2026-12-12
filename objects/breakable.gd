extends Node2D
@onready var area_2d: Area2D = %Area2D
@onready var destroy: AudioStreamPlayer = $PunchHeavy1
@onready var punch: AudioStreamPlayer = $"PunchHeavy(1)"

@onready var destroyshort = preload("res://vfx/destroyshort.tscn")

var hp = 60

func hit(dmg):
	punch.play()
	hp -= dmg

func _process(delta: float) -> void:
	if hp <= 0:
		var instance = destroyshort.instantiate()
		instance.global_position = global_position
		get_parent().add_child(instance)
		destroy.play()
		queue_free()
