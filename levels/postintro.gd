extends Node2D

const TEXT_1 = preload("res://extra/dialogues/text1.tscn")
const potions = preload("res://gui/potions/potionatk.tscn")
const potions2 = preload("res://gui/potions/potionhealing.tscn")
const potions3 = preload("res://gui/potions/potionspeed.tscn")

@export_file("*.tscn") var strong: String

var idk = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_area_2d_area_entered(area: Area2D) -> void:
	if idk == false:
		var instance = TEXT_1.instantiate()
		add_child(instance)
		idk = true
		var instan2 = potions.instantiate()
		add_child(instan2)
		var instan3 = potions2.instantiate()
		add_child(instan3)
		var instan4 = potions3.instantiate()
		add_child(instan4)
	
	await get_tree().create_timer(2.5, true, false, true).timeout
	
	
func _on_area_2d_2_area_entered(area: Area2D) -> void:
	Fadeinout.fadein()
	await get_tree().create_timer(0.75).timeout
	Fadeinout.fadeout()
	get_tree().change_scene_to_file(strong)
