extends Node

var SPEED = 250.0
var health = 100
var recuperation = 6
var attackdamage = 20

func _ready() -> void:
	Engine.time_scale = 1

func hitstop(time, speed):
	if speed == null:
		Engine.time_scale = 0
	else:
		Engine.time_scale = speed
	await get_tree().create_timer(time, true, false, true).timeout
	Engine.time_scale = 1
