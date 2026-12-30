extends Obstacle

@onready var orchestral_hit_1: AudioStreamPlayer3D = $OrchestralHit1
@onready var orchestral_hit_2: AudioStreamPlayer3D = $OrchestralHit2
@onready var anim: AnimationPlayer = $Anim

func _on_area_3d_body_entered(body: Node3D) -> void :
	if body.name == "Player":
		if Game.instance.shifting:
			Utils.play_with_random_pitch(orchestral_hit_2, 0.95, 1.25)
			Game.instance.GLOBAL_OBSTACLE_SPEED *= 1.25
			Game.instance.score *= 1.5
			body.velocity.y = body.JUMP_VELOCITY * 3.25
		else:
			Utils.play_with_random_pitch(orchestral_hit_1, 0.95, 1.25)
			body.velocity.y = body.JUMP_VELOCITY * 2
		anim.play("touch")
		body.CAN_DIE = false
		await get_tree().create_timer(3.5).timeout
		body.CAN_DIE = true
