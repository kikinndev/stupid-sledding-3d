extends Node

const SAVE_PATH = "user://save.json"

var save_data = {
	"owned_skins" = {},
	"owned_sleds" = {},
	"coins" = 0,
	"highscore" = 0,
	"current_skin" = 0,
}

func save_file():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data, "\t"))
		file.close()

func load_file():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var savefile = JSON.parse_string(file.get_as_text())
			file.close()
			if savefile:
				save_data = savefile
				print("Save loaded!")
		else:
			print("Failed to load save.")
	else:
		print("No save file found, using defaults.")
