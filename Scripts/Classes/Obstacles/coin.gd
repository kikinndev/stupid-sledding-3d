extends Obstacle

@onready var coin_sfx: AudioStreamPlayer3D = $Coin
@onready var anim: AnimationPlayer = $Anim

func _physics_process(delta: float) -> void:
	super(delta)
	rotate_y(5 * delta)

func _on_area_3d_body_entered(body: Node3D) -> void :
	if body.name == "Player":
		Utils.play_with_random_pitch(coin_sfx, 0.9, 1.2)
		anim.play("touch")
		Game.instance.update_coins(SaveManager.save_data["coins"] + 1)
		await get_tree().create_timer(0.79).timeout
		queue_free()
