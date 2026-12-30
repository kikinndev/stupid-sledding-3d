class_name Obstacle
extends Node3D

@export var SPEED: int = 5
@export var SHOULD_DIE: bool = true
@export var RANDOM_ROTATION: bool = false
@export var RANDOM_SCALE: bool = false
@export_enum("UP", "DOWN", "LEFT", "RIGHT") var DIRECTION

var original_speed

func _ready() -> void :
	original_speed = SPEED
	if RANDOM_ROTATION:
		rotation_degrees.y = randf_range(0, 360)
	if RANDOM_SCALE:
		var random = randf_range(scale.x - 0.15, scale.x + 0.15)
		scale = Vector3(random, random, random)

func _physics_process(delta: float) -> void:
	SPEED = (original_speed + Game.instance.GLOBAL_OBSTACLE_SPEED) * Game.instance.SHIFT_BOOST
	match DIRECTION:
		0:
			if (position.x < -80): queue_free()
			position.x -= SPEED * delta
		1:
			if (position.x > 80): queue_free()
			position.x += SPEED * delta
		2:
			if (position.z < 80): queue_free()
			position.z += SPEED * delta
		3:
			if (position.x > -80): queue_free()
			position.x -= SPEED * delta

func _on_area_3d_body_entered(body: Node3D) -> void :
	if body.name == "Player" and SHOULD_DIE and body.CAN_DIE:
		body.explosion_particle.emitting = true
		#get_node("/root/Main/Sounds/Explosion").play()
		body.IS_ROTATING = true
		body.IS_FALLING = true
		body.CAN_MOVE = false
		body.name = "DeadPlayer"
		Game.instance.CAN_SPAWN_OBSTACLES = false
		Game.instance.GAME_RUNNING = false
		#get_node("/root/Main/Sounds/Gameover").play()
		#anim.play("gameover")
		get_tree().reload_current_scene()
