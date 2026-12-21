extends Node

# Global game data shared by every scene (registered as the autoload "GameState").
# Keeps settings and the list of worlds, and saves them to the user folder.

const SETTINGS_PATH := "user://settings.json"
const WORLDS_PATH := "user://worlds.json"

# Settings the player can change in the Options screen.
var settings: Dictionary = {
	"fullscreen": false,
	"vsync": true,
	"render_distance": 3,
	"fov": 75.0,
	"mouse_sensitivity": 0.002,
	"invert_mouse_y": false,
	"show_fps": false,
	"day_night": true,
	"weather": true,
	"time_speed": 1.0,
	"shadows": true,
	"fog": true,
}

# Each world is a Dictionary: {"name": String, "seed": int, "mode": String}.
var worlds: Array = []

# The world chosen in the menu, read by the world scene when it loads.
var current_world: Dictionary = {}


func _ready() -> void:
	load_settings()
	load_worlds()
	apply_display_settings()


func load_settings() -> void:
	var parsed = read_json(SETTINGS_PATH)
	if parsed is Dictionary:
		settings.merge(parsed, true)


func save_settings() -> void:
	write_json(SETTINGS_PATH, settings)


# Applies the window and VSync settings to the operating system window.
func apply_display_settings() -> void:
	if settings.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if settings.vsync else DisplayServer.VSYNC_DISABLED
	)


func load_worlds() -> void:
	var parsed = read_json(WORLDS_PATH)
	if parsed is Array:
		worlds = parsed


func save_worlds() -> void:
	write_json(WORLDS_PATH, worlds)


# Creates a world and saves the list. An empty seed becomes a random number.
# Numeric seeds are used as they are; text seeds are turned into a number.
func create_world(world_name: String, seed_text: String, mode: String) -> Dictionary:
	var world_seed: int
	if seed_text.strip_edges() == "":
		world_seed = randi()
	elif seed_text.is_valid_int():
		world_seed = seed_text.to_int()
	else:
		world_seed = seed_text.hash()

	var world := {"name": world_name, "seed": world_seed, "mode": mode}
	worlds.append(world)
	save_worlds()
	return world


func delete_world(index: int) -> void:
	if index >= 0 and index < worlds.size():
		worlds.remove_at(index)
		save_worlds()


func open_world(index: int) -> void:
	if index < 0 or index >= worlds.size():
		return
	current_world = worlds[index]
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func read_json(path: String):
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	return JSON.parse_string(file.get_as_text())


func write_json(path: String, data) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write %s" % path)
		return
	file.store_string(JSON.stringify(data, "\t"))
