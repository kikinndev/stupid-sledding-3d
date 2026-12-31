class_name Game extends Node3D

@export var GAME_RUNNING = true
@export var GLOBAL_OBSTACLE_SPEED: float = 1.0
@export var CAN_SPAWN_OBSTACLES: bool = true
@export var SHIFT_BOOST: int = 1
@export var SPAWN_GROUPS: int = 8
@export var OBSTACLE_RESOURCES: Dictionary[String, ObstacleData] = {}

@onready var score_label: RichTextLabel = $UI/Score
@onready var coin_label: RichTextLabel = $UI/Coin

var score: int = 0
var last_milestone: int = 0
var shifting: bool = false

static var instance: Game

func _enter_tree() -> void:
	instance = self

func _exit_tree() -> void:
	if instance == self:
		instance = null

func _ready() -> void:
	SaveManager.load_file()
	Player.instance.current_skin = SaveManager.save_data["current_skin"]
	Player.instance.update_skin()
	coin_label.text = "- COINS: %s -" % int(SaveManager.save_data["coins"])
	while CAN_SPAWN_OBSTACLES:
		await get_tree().create_timer(0.5).timeout
		for i in range(randi_range(1, SPAWN_GROUPS)):
			var can_spawn = false
			var item
			while not can_spawn:
				item = pick_obstacle()
				if OBSTACLE_RESOURCES[item]["min_score"] <= score:
					can_spawn = true
			spawn_obstacle(item, 20 + (i * 2), 0, randf_range(-30, 30))

func pick_obstacle():
	var total = 0
	for data in OBSTACLE_RESOURCES.values():
		total += data["chance"]
	var roll = randi_range(1, total)
	var current = 0
	for id in OBSTACLE_RESOURCES.keys():
		current += OBSTACLE_RESOURCES[id]["chance"]
		if roll <= current:
			return id

func spawn_obstacle(obstacle_id: String, x: float, y: float, z: float):
	var resource = OBSTACLE_RESOURCES[obstacle_id]["scene"]
	var scene: Obstacle = resource.instantiate()

	scene.position.x = x
	scene.position.y = y
	scene.position.z = z

	add_child(scene)

func update_score(new_score: int):
	score = new_score
	score_label.text = "SCORE: %s | HS: %s" % [score, int(SaveManager.save_data["highscore"])]

func update_coins(new_coin: int):
	SaveManager.save_data["coins"] = new_coin
	SaveManager.save_file()
	coin_label.text = "- COINS: %s -" % new_coin

func save_highscore() -> void:
	SaveManager.save_data["highscore"] = score
	SaveManager.save_file()

func check_for_highscore() -> bool:
	if score > 0 and score >= SaveManager.save_data["highscore"]:
		return true
	return false

func die(body) -> void:
	if check_for_highscore():
		save_highscore()
	body.explosion_particle.emitting = true
	body.get_node("Explosion2").play()
	body.IS_ROTATING = true
	body.IS_FALLING = true
	body.CAN_MOVE = false
	body.name = "DeadPlayer"
	Game.instance.CAN_SPAWN_OBSTACLES = false
	Game.instance.GAME_RUNNING = false
	get_tree().reload_current_scene()

func _physics_process(delta: float) -> void:
	if GAME_RUNNING:
		update_score(score + round(1.35 * (SHIFT_BOOST * 1.7)))
		if floor(score / 2500) > last_milestone:
			last_milestone = floor(score / 2500)
			var random = randi_range(-1, 1)
			SPAWN_GROUPS = clamp(SPAWN_GROUPS + random, 1, 25)
		GLOBAL_OBSTACLE_SPEED += 0.0015
		
		if Input.is_action_pressed("faster"):
			shifting = true
			SHIFT_BOOST = 2
		else:
			shifting = false
			SHIFT_BOOST = 1
