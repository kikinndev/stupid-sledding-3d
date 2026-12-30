class_name Player
extends CharacterBody3D

@onready var anim: AnimationPlayer = $Anim
@onready var slide_particle: GPUParticles3D = $Slide
@onready var explosion_particle: GPUParticles3D = $Explosion
@onready var player_skins: Node3D = $Skins/PlayerSkins

@export var SPEED: float = 5.0
@export var JUMP_VELOCITY: float = 4.5
@export var CAN_MOVE: bool = true
@export var IS_ROTATING: bool = false
@export var IS_FALLING: bool = false
@export var CAN_DIE: bool = true

var current_skin: int = 0
var max_skin: int = 4

static var instance: Player

func _enter_tree() -> void:
	instance = self

func _exit_tree() -> void:
	if instance == self:
		instance = null

func _physics_process(delta: float) -> void:
	if IS_FALLING:
		position.x -= 10 * delta
		slide_particle.emitting = false
	if IS_ROTATING:
		rotate_y(10 * delta)
		slide_particle.emitting = false
	if not CAN_MOVE:
		anim.play("idle")
		slide_particle.emitting = false
		return
	
	if Input.is_action_just_pressed("up"):
		current_skin += 1
		if current_skin > max_skin:
			current_skin = 0
		if current_skin < 0:
			current_skin = max_skin
		SaveManager.save_data["current_skin"] = current_skin
		SaveManager.save_file()
		update_skin()
	if Input.is_action_just_pressed("down"):
		current_skin -= 1
		if current_skin > max_skin:
			current_skin = 0
		if current_skin < 0:
			current_skin = max_skin
		SaveManager.save_data["current_skin"] = current_skin
		SaveManager.save_file()
		update_skin()
	
	if not is_on_floor():
		slide_particle.emitting = false
		velocity += get_gravity() * delta
	else:
		CAN_DIE = true
		slide_particle.emitting = true
	
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var direction := Input.get_axis("right", "left")
	if direction:
		velocity.z = direction * SPEED
		if direction < 0:
			anim.play("right")
		else:
			anim.play("left")
	else:
		anim.play("idle")
		velocity.z = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

func update_skin():
	for child in player_skins.get_children():
		child.hide()
	player_skins.get_child(current_skin).show()
