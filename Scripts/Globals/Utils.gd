extends Node

func play_with_random_pitch(sound: Variant, min: float, max: float):
	sound.pitch_scale = randf_range(min, max)
	sound.play()
