extends CharacterBody2D


var JUMP_VELOCITY = -300.0
var enemyinhb = false
var idk = false
var knockback: Vector2

signal hpchange

@onready var sprite: AnimatedSprite2D = %AnimatedSprite2D
@onready var timer: Timer = %Timer
@onready var attackhb: CollisionShape2D = %CollisionShape2D
@onready var area_2d: Area2D = %Area2D
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var cd: Timer = %cd
@onready var iframes: Timer = %iframes
@onready var down: Area2D = $AnimatedSprite2D/down
@onready var camera: Camera2D = get_tree().get_first_node_in_group("camera")
@onready var slide_flesh: AudioStreamPlayer = $SlideFlesh

@onready var hurt: AudioStreamPlayer = $V1Hurt
@onready var slide: AudioStreamPlayer = $SlideWood
@onready var hp_get: AudioStreamPlayer = $HpGet
@onready var walk: AudioStreamPlayer = $Footsteps
@onready var swoon: AudioStreamPlayer = $"724716GreyfeatherSwordSlashEnergyWave"

@export_file ("*.tscn") var strong: String

@onready var landvfx = load("res://vfx/landvfx.tscn")


enum STATE {
	falling,
	jumping,
	floor,
	running,
	walling,
	agacharse,
	knockback,
	DIE
} 

var state_now := STATE.falling

var ihatethis = 30

func _ready() -> void:
	change_state(state_now)

func change_state(to: STATE):
	if state_now == to:
		return

	state_now = to

	match state_now:
		STATE.DIE:
			sprite.play("DIE")
			velocity.x = 0
			Fadeinout.fadein()
			await get_tree().create_timer(1.0).timeout
			Fadeinout.fadeout()
			Hitstop.health = 100
			get_tree().reload_current_scene()



func _physics_process(delta: float) -> void:
	
	var previus_state = state_now
	var stop = false
	#died of death
	if Hitstop.health <= 0 and state_now != STATE.DIE:
		change_state(STATE.DIE)

	if state_now == STATE.DIE:
		if stop == true:
			velocity.y = 0
			velocity.x = 0
		if stop == false:
			velocity += get_gravity() * delta
		move_and_slide()
		if velocity.y == 0:
			stop = true
		return

	
	# Add the gravity.
	if state_now == STATE.falling:
		velocity += get_gravity() * delta

	# JUMP.
	if Input.is_action_just_pressed("jump") and state_now == STATE.floor:
		change_state(STATE.jumping)
		velocity.y = JUMP_VELOCITY
	if Input.is_action_just_released("jump") and state_now == STATE.jumping:
		velocity.y = 0
		change_state(STATE.falling)
	if is_on_floor() and not Input.is_action_just_pressed("jump") and not Input.is_action_just_pressed("move_down") and not state_now == STATE.agacharse:
		change_state(STATE.floor)
		ihatethis = 30
	if not is_on_floor() and state_now == STATE.floor:
		change_state(STATE.falling)
	if Input.is_action_pressed("jump"):
		velocity.y = velocity.y + 12.5
	if state_now == STATE.jumping and velocity.y >= 0:
		change_state(STATE.falling)

	# BASIC MOVEMENT
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * Hitstop.SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, Hitstop.SPEED)
	
	if idk == false:
		if Input.is_action_just_pressed("move_right"):
			sprite.flip_h = false
			attackhb.position.x = abs(attackhb.position.x)
		if Input.is_action_just_pressed("move_left"):
			sprite.flip_h = true
			attackhb.position.x = -abs(attackhb.position.x)
	
	
	#wall climb or something
	if is_on_wall() and timer.is_stopped() and not is_on_floor():
		change_state(STATE.walling)

	if state_now == STATE.walling:
		velocity.y = ihatethis
		ihatethis = ihatethis + 6



	if state_now == STATE.walling and not is_on_wall():
		velocity.y = 0
		if is_on_floor() and not state_now == STATE.agacharse:
			change_state(STATE.floor)
			ihatethis = 30
		else:
			change_state(STATE.falling)
	if state_now == STATE.walling and Input.is_action_just_pressed("jump"):
		change_state(STATE.jumping)
		sprite.play("jump")
		velocity.y = JUMP_VELOCITY
		timer.start()
	
	if state_now == STATE.walling and not is_on_wall():
		change_state(STATE.falling)
	
	#attack
	if Input.is_action_just_pressed("attack") and cd.is_stopped():
		if not is_on_floor():
			velocity.y /= 2.0
		cd.start()
		idk = true
		if Input.is_action_pressed("move_up"):
			sprite.play("attackingup")
			animation.play("attakingup")
		elif Input.is_action_pressed("move_down") and not is_on_floor():
			sprite.play("attackingdown")
			animation.play("attackingdown")
		else:
			sprite.play("attacking")
			animation.play("attack")
		swoon.pitch_scale = randf_range(0.8, 1.2)
		swoon.play()
		await get_tree().create_timer(0.25).timeout
		idk = false
	
	#agacharse
	if state_now == STATE.floor and Input.is_action_just_pressed("move_down"):
		change_state(STATE.agacharse)
		
	if state_now == STATE.agacharse:
		Hitstop.SPEED = 0
	
	if state_now == STATE.agacharse and Input.is_action_just_released("move_down"):
		Hitstop.SPEED = 250
		sprite.play("agacharsesalir")
		change_state(STATE.floor)
	
	#sprites
	if state_now == STATE.DIE:
		sprite.play("DIE")
		
	if idk == false:
		if state_now == STATE.floor and velocity.x == 0:
			sprite.play("idle")
		if not velocity.x == 0 and state_now == STATE.floor:
			sprite.play("walk")
		if state_now == STATE.jumping and Input.is_action_just_pressed("jump") and is_on_floor() and not sprite.animation == "jump":
			sprite.play("jump")
		if state_now == STATE.falling:
			sprite.play("fall")
		if state_now == STATE.agacharse:
			sprite.play("agacharse")
		if state_now == STATE.walling:
			sprite.play("walling")
	
	print(Hitstop.attackdamage)
	
	#v/s fx
	if previus_state == STATE.falling and state_now == STATE.floor:
		var instance = landvfx.instantiate()
		instance.global_position = global_position
		get_parent().add_child(instance)
	if sprite.animation == "walk":
		if not walk.playing:
			walk.play()
	else:
		walk.stop()
	if sprite.animation == "walling":
		if not slide.playing:
			slide.play()
	else:
		slide.stop()

	move_and_slide()
	

func _on_animated_sprite_2d_animation_finished() -> void:
	if sprite.animation == "jump":
		sprite.play("fall")
	if sprite.animation == "DIE":
		sprite.play("die idle")


func _on_area_2d_area_entered(area) -> void:
	if area.is_in_group("hurtbox"):
		var parent = area.get_parent()
		parent.hit(Hitstop.attackdamage)
		if Hitstop.health < 100:
			Hitstop.health += Hitstop.recuperation
			hp_get.play()
		if animation.current_animation == "attackingdown":
			velocity.y -= 300.0

func hit(dmg):
	if iframes.is_stopped():
		hurt.play()
		Hitstop.health -= dmg
		hpchange.emit()
		print(Hitstop.health)
		iframes.start()

func get_knockback(kbdir, power):
	velocity = kbdir * power
