extends CharacterBody2D

var hp = 1000
const SPEED = 150.0



var turning = false
var attacking = false

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var circle: Area2D = $circle
@onready var max: CharacterBody2D = %max
@onready var dashhb: Area2D = $dash
@onready var downhb: Area2D = $down
@onready var jumphb: Area2D = $jump
@onready var cd: Timer = %cd
@export var white_flash: ShaderMaterial

@onready var c1: CollisionShape2D = $circle/CollisionShape2D2
@onready var c2: CollisionShape2D = $dash/CollisionShape2D2
@onready var c3: CollisionShape2D = $down/CollisionShape2D2
@onready var c4: CollisionShape2D = $jump/CollisionShape2D2
@onready var c5: CollisionShape2D = $big/CollisionShape2D2
@onready var camera: Camera2D = get_tree().get_first_node_in_group("camera")
@onready var landvfx = preload("res://vfx/destroy.tscn")

@onready var punch_heavy: AudioStreamPlayer = $PunchHeavy
@onready var parriable: AudioStreamPlayer = $ParriableAttackIndicationUltrakillSfxs

var distance = 0


enum STATE {
	walk,
	circleattack,
	dash,
	jump,
	downattack,
	big,
	DIE,
	turning,
	nothing
} 

var state_now := STATE.nothing


func _ready() -> void:
	change_state(state_now)
	c1.disabled = true
	c2.disabled = true
	c3.disabled = true
	c4.disabled = true
	c5.disabled = true
	#i disabled a bomb! (c4)

func change_state(to: STATE):
	state_now = to
	
	match state_now:
		STATE.walk:
			pass
		STATE.DIE:
			animated_sprite_2d.play("die")
			Hitstop.hitstop(3, 0.5)
			velocity.x = 0



func _physics_process(delta: float) -> void:
	cd.wait_time = 1.5
	if hp < 500:
		cd.wait_time = 1.3
	
	if hp <= 0:
		change_state(STATE.DIE)
	
	
	distance = global_position.distance_to(max.global_position)
	
	if state_now == STATE.turning:
		move_and_slide()
		return
	
	#walk
	if not is_on_floor():
		velocity += get_gravity() * delta
	if state_now == STATE.walk:
		if not attacking and not turning:
			var direction = global_position.direction_to(max.global_position)
			velocity.x = direction.x * SPEED
		else:
			velocity.x = 0
	
	#circl- ops. nothing here 
	
	#state changes
	if state_now == STATE.walk and distance < 80 and cd.is_stopped():
		if hp < 500:
			var iultrahatethis = randi_range(1, 3)
			if iultrahatethis == 1:
				change_state(STATE.circleattack)
			elif iultrahatethis == 2:
				change_state(STATE.downattack)
			else:
				change_state(STATE.big)
		else:
			if randi_range(1, 2):
				change_state(STATE.circleattack)
			else:
				change_state(STATE.downattack)
		attack()
	elif state_now == STATE.walk and distance > 120 and cd.is_stopped():
		if randi_range(1, 2) == 2:
			change_state(STATE.dash)
		else:
			change_state(STATE.jump)
		attack()

	if state_now == STATE.walk and not turning:
		if (max.global_position.x < global_position.x and not animated_sprite_2d.flip_h) or (max.global_position.x > global_position.x and animated_sprite_2d.flip_h):
			turn()
	
	#print(distance)
	#anims
	
	if state_now == STATE.walk:
		animated_sprite_2d.play("walk")
	
	move_and_slide()

@onready var area_2d: Area2D = $Area2D

func turn():
	if state_now == STATE.turning:
		return
	
	change_state(STATE.turning)
	turning = true
	velocity.x = 0
	
	animated_sprite_2d.play("turn")
	await get_tree().create_timer(0.25).timeout
	if animated_sprite_2d.flip_h == true:
		animated_sprite_2d.flip_h = false
		dashhb.position.x = abs(dashhb.position.x)
		downhb.position.x = abs(downhb.position.x)
		jumphb.position.x = abs(jumphb.position.x)
	else:
		animated_sprite_2d.flip_h = true
		dashhb.position.x = -abs(dashhb.position.x)
		downhb.position.x = -abs(downhb.position.x)
		jumphb.position.x = -abs(jumphb.position.x)
	await get_tree().create_timer(0.25).timeout
	turning = false
	change_state(STATE.walk)

func attack():
	if attacking:
		return
	
	cd.start()
	velocity.x = 0
	
	attacking = true
	punch_heavy.pitch_scale = randf_range(0.8, 1.2)
	
	if state_now == STATE.circleattack:
		parriable.pitch_scale = 0.8
		parriable.play()
		animation_player.play("circle")
		await get_tree().create_timer(0.1).timeout
		if animated_sprite_2d.flip_h == true:
			velocity.x -= 150
		else:
			velocity.x += 150
		await get_tree().create_timer(0.55).timeout
		change_state(STATE.walk)
		attacking = false
	if state_now == STATE.downattack:
		parriable.pitch_scale = 1
		parriable.play()
		animation_player.play("down")
		await get_tree().create_timer(0.1).timeout
		if animated_sprite_2d.flip_h == true:
			velocity.x -= 400
		else:
			velocity.x += 400
		await get_tree().create_timer(0.4).timeout
		change_state(STATE.walk)
		attacking = false
	if state_now == STATE.dash:
		parriable.pitch_scale = 0.8
		parriable.play()
		animation_player.play("dash")
		await get_tree().create_timer(0.2).timeout
		if animated_sprite_2d.flip_h == true:
			velocity.x -= 600
		else:
			velocity.x += 600
		await get_tree().create_timer(1.0).timeout
		change_state(STATE.walk)
		attacking = false
	if state_now == STATE.big:
		parriable.pitch_scale = 0.6
		parriable.play()
		animation_player.play("big")
		await get_tree().create_timer(0.35).timeout
		camera.shake_camera(50)
		var instance = landvfx.instantiate()
		instance.global_position = global_position
		get_parent().add_child(instance)
		await get_tree().create_timer(0.85).timeout
		if randi_range(1, 2) == 2:
			change_state(STATE.dash)
		else:
			change_state(STATE.jump)
		attacking = false
		attack()
	if state_now == STATE.jump:
		parriable.pitch_scale = 1
		parriable.play()
		animation_player.play("jump")
		await get_tree().create_timer(0.2).timeout
		if animated_sprite_2d.flip_h == true:
			velocity.x -= 500
		else:
			velocity.x += 500
		velocity.y -= 350
		await get_tree().create_timer(1.0).timeout
		change_state(STATE.walk)
		attacking = false

func hit(dmg):
	velocity.x = -sign(max.global_position.x - global_position.x) * 80
	animated_sprite_2d.material = white_flash
	var knockback = 50.0
	hp -= dmg

	if max.global_position.x > global_position.x:
		velocity.x = -knockback
	else:
		velocity.x = knockback
	
	#last
	await get_tree().create_timer(0.1).timeout
	animated_sprite_2d.material = null


func _on_dash_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		camera.shake_camera(100)
		Hitstop.hitstop(0.2, 0)
		var parent = area.get_parent()
		parent.hit(40)
		var kbdir = global_position.direction_to(parent.global_position)
		parent.get_knockback(kbdir, 800)

func _on_circle_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		camera.shake_camera(100)
		Hitstop.hitstop(0.2, 0)
		var parent = area.get_parent()
		parent.hit(40)
		var kbdir = global_position.direction_to(parent.global_position)
		parent.get_knockback(kbdir, 700)


func _on_down_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		camera.shake_camera(100)
		Hitstop.hitstop(0.2, 0)
		var parent = area.get_parent()
		parent.hit(40)
		var kbdir = global_position.direction_to(parent.global_position)
		parent.get_knockback(kbdir, 700)


func _on_jump_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		camera.shake_camera(100)
		Hitstop.hitstop(0.2, 0)
		var parent = area.get_parent()
		parent.hit(40)
		var kbdir = global_position.direction_to(parent.global_position)
		parent.get_knockback(kbdir, 700)


func _on_big_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		camera.shake_camera(100)
		Hitstop.hitstop(0.2, 0)
		var parent = area.get_parent()
		parent.hit(50)
		var kbdir = global_position.direction_to(parent.global_position)
		parent.get_knockback(kbdir, 700)
