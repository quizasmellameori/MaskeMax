extends GPUParticles2D
@onready var punch_heavy_1: AudioStreamPlayer = $PunchHeavy1


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	punch_heavy_1.play()
