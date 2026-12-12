extends Area2D

@onready var landing: AudioStreamPlayer = $Landing
@onready var damage: CharacterBody2D = %damage
@onready var fuerza: AudioStreamPlayer = $"../Fuerza"
@onready var sprite: Sprite2D = $"../CanvasLayer/Sprite2D"

@onready var animation: AnimationPlayer = $AnimationPlayer

enum STATE {
	walk,
	nothing
}

var truent = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.visible = false

func _process(delta: float) -> void:
	if truent == true:
		if not fuerza.playing:
			fuerza.play()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _on_area_entered(area: Area2D) -> void:
	if truent == false:
		landing.play()
		animation.play("title")
		sprite.visible = true
		await get_tree().create_timer(2.5).timeout
		truent = true
		damage.change_state(STATE.walk)
	
