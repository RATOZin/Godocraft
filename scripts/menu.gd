extends Control

# Main menu: title screen, world selection, world creation and options.
# Every screen is built in code and shown or hidden with show_screen().

var screens: Dictionary = {}

var world_list: ItemList
var new_world_name: LineEdit
var new_world_seed: LineEdit
var new_world_mode: OptionButton

# Video tab controls.
var fullscreen_check: CheckBox
var vsync_check: CheckBox
var render_label: Label
var render_slider: HSlider
var fov_label: Label
var fov_slider: HSlider
var fps_check: CheckBox

# Controls tab controls.
var sensitivity_label: Label
var sensitivity_slider: HSlider
var invert_check: CheckBox

# Graphics tab controls.
var shadows_check: CheckBox
var fog_check: CheckBox

# World tab controls.
var day_night_check: CheckBox
var weather_check: CheckBox
var time_speed_label: Label
var time_speed_slider: HSlider


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var background := ColorRect.new()
	background.color = Color(0.08, 0.1, 0.12)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	build_title_screen()
	build_world_select_screen()
	build_create_world_screen()
	build_options_screen()
	show_screen("title")


# Creates a centered column for one screen and registers it under a name.
func make_screen(screen_name: String) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)

	screens[screen_name] = center
	return box


func show_screen(screen_name: String) -> void:
	for key in screens:
		screens[key].visible = key == screen_name
	if screen_name == "worlds":
		refresh_world_list()
	elif screen_name == "options":
		refresh_options()


func make_button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(320, 48)
	button.pressed.connect(callback)
	return button


func make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	return label


func build_title_screen() -> void:
	var box := make_screen("title")
	box.add_child(make_label("Minecraft in godot", 48))
	box.add_child(make_label(" ", 12))
	box.add_child(make_button("SinglePlayer", show_screen.bind("worlds")))
	box.add_child(make_button("Settings", show_screen.bind("options")))
	box.add_child(make_button("Exit", get_tree().quit))


func build_world_select_screen() -> void:
	var box := make_screen("worlds")
	box.add_child(make_label("Select World", 32))

	world_list = ItemList.new()
	world_list.custom_minimum_size = Vector2(480, 280)
	box.add_child(world_list)

	box.add_child(make_button("Play", play_selected_world))
	box.add_child(make_button("Create new world", show_screen.bind("create")))
	box.add_child(make_button("Delete world", delete_selected_world))
	box.add_child(make_button("Back", show_screen.bind("title")))


func refresh_world_list() -> void:
	world_list.clear()
	for world in GameState.worlds:
		world_list.add_item("%s  (%s)" % [world.get("name", "No name"), world.get("mode", "Survive")])


func play_selected_world() -> void:
	var selected := world_list.get_selected_items()
	if selected.is_empty():
		return
	GameState.open_world(selected[0])


func delete_selected_world() -> void:
	var selected := world_list.get_selected_items()
	if selected.is_empty():
		return
	GameState.delete_world(selected[0])
	refresh_world_list()


func build_create_world_screen() -> void:
	var box := make_screen("create")
	box.add_child(make_label("Create new world", 32))

	new_world_name = LineEdit.new()
	new_world_name.placeholder_text = "World's name"
	new_world_name.text = "New world"
	new_world_name.custom_minimum_size = Vector2(320, 0)
	box.add_child(new_world_name)

	new_world_seed = LineEdit.new()
	new_world_seed.placeholder_text = "Seed"
	new_world_seed.custom_minimum_size = Vector2(320, 0)
	box.add_child(new_world_seed)

	new_world_mode = OptionButton.new()
	new_world_mode.add_item("Survive")
	new_world_mode.add_item("Creative")
	new_world_mode.add_item("Hardcore")
	box.add_child(new_world_mode)

	box.add_child(make_button("Create", create_world_pressed))
	box.add_child(make_button("Cancel", show_screen.bind("worlds")))


func create_world_pressed() -> void:
	var world_name := new_world_name.text.strip_edges()
	if world_name == "":
		world_name = "New world"
	var mode_text := new_world_mode.get_item_text(new_world_mode.selected)
	GameState.create_world(world_name, new_world_seed.text, mode_text)
	new_world_seed.text = ""
	show_screen("worlds")


# Options screen with two tabs: Vídeo (display and graphics) and Controles (mouse).
func build_options_screen() -> void:
	var box := make_screen("options")
	box.add_child(make_label("Options", 32))

	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(540, 380)
	box.add_child(tabs)

	# --- Video tab ---
	var video := VBoxContainer.new()
	video.name = "Vídeo"
	video.add_theme_constant_override("separation", 14)
	tabs.add_child(video)

	fullscreen_check = CheckBox.new()
	fullscreen_check.text = "Fullscreen"
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	video.add_child(fullscreen_check)

	vsync_check = CheckBox.new()
	vsync_check.text = "VSync"
	vsync_check.toggled.connect(_on_vsync_toggled)
	video.add_child(vsync_check)

	render_label = Label.new()
	video.add_child(render_label)
	render_slider = HSlider.new()
	render_slider.min_value = 2
	render_slider.max_value = 8
	render_slider.step = 1
	render_slider.custom_minimum_size = Vector2(380, 24)
	render_slider.value_changed.connect(_on_render_changed)
	video.add_child(render_slider)

	fov_label = Label.new()
	video.add_child(fov_label)
	fov_slider = HSlider.new()
	fov_slider.min_value = 50.0
	fov_slider.max_value = 110.0
	fov_slider.step = 1.0
	fov_slider.custom_minimum_size = Vector2(380, 24)
	fov_slider.value_changed.connect(_on_fov_changed)
	video.add_child(fov_slider)

	fps_check = CheckBox.new()
	fps_check.text = "Show FPS"
	fps_check.toggled.connect(_on_fps_toggled)
	video.add_child(fps_check)

	# --- Controls tab ---
	var controls := VBoxContainer.new()
	controls.name = "Constrols"
	controls.add_theme_constant_override("separation", 14)
	tabs.add_child(controls)

	sensitivity_label = Label.new()
	controls.add_child(sensitivity_label)
	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.0005
	sensitivity_slider.max_value = 0.006
	sensitivity_slider.step = 0.0001
	sensitivity_slider.custom_minimum_size = Vector2(380, 24)
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	controls.add_child(sensitivity_slider)

	invert_check = CheckBox.new()
	invert_check.text = "Invert y mouse axis"
	invert_check.toggled.connect(_on_invert_toggled)
	controls.add_child(invert_check)

	# --- Graphics tab ---
	var graphics := VBoxContainer.new()
	graphics.name = "Graphics"
	graphics.add_theme_constant_override("separation", 14)
	tabs.add_child(graphics)

	shadows_check = CheckBox.new()
	shadows_check.text = "Sun shadows"
	shadows_check.toggled.connect(_on_shadows_toggled)
	graphics.add_child(shadows_check)

	fog_check = CheckBox.new()
	fog_check.text = "Mist in the distance"
	fog_check.toggled.connect(_on_fog_toggled)
	graphics.add_child(fog_check)

	# --- World tab ---
	var world_tab := VBoxContainer.new()
	world_tab.name = "World"
	world_tab.add_theme_constant_override("separation", 14)
	tabs.add_child(world_tab)

	day_night_check = CheckBox.new()
	day_night_check.text = "Day and night cycle"
	day_night_check.toggled.connect(_on_day_night_toggled)
	world_tab.add_child(day_night_check)

	weather_check = CheckBox.new()
	weather_check.text = "Ambience"
	weather_check.toggled.connect(_on_weather_toggled)
	world_tab.add_child(weather_check)

	time_speed_label = Label.new()
	world_tab.add_child(time_speed_label)
	time_speed_slider = HSlider.new()
	time_speed_slider.min_value = 0.25
	time_speed_slider.max_value = 4.0
	time_speed_slider.step = 0.25
	time_speed_slider.custom_minimum_size = Vector2(380, 24)
	time_speed_slider.value_changed.connect(_on_time_speed_changed)
	world_tab.add_child(time_speed_slider)

	box.add_child(make_button("Done", finish_options))


func refresh_options() -> void:
	fullscreen_check.button_pressed = GameState.settings.fullscreen
	vsync_check.button_pressed = GameState.settings.vsync
	render_slider.value = GameState.settings.render_distance
	fov_slider.value = GameState.settings.fov
	fps_check.button_pressed = GameState.settings.show_fps
	sensitivity_slider.value = GameState.settings.mouse_sensitivity
	invert_check.button_pressed = GameState.settings.invert_mouse_y
	shadows_check.button_pressed = GameState.settings.shadows
	fog_check.button_pressed = GameState.settings.fog
	day_night_check.button_pressed = GameState.settings.day_night
	weather_check.button_pressed = GameState.settings.weather
	time_speed_slider.value = GameState.settings.time_speed
	_on_time_speed_changed(time_speed_slider.value)
	_on_render_changed(render_slider.value)
	_on_fov_changed(fov_slider.value)
	_on_sensitivity_changed(sensitivity_slider.value)


func _on_fullscreen_toggled(on: bool) -> void:
	GameState.settings.fullscreen = on
	GameState.apply_display_settings()


func _on_vsync_toggled(on: bool) -> void:
	GameState.settings.vsync = on
	GameState.apply_display_settings()


func _on_render_changed(value: float) -> void:
	GameState.settings.render_distance = int(value)
	render_label.text = "Render Distance: %d chunks" % int(value)


func _on_fov_changed(value: float) -> void:
	GameState.settings.fov = value
	fov_label.text = "FOV: %d" % int(value)


func _on_fps_toggled(on: bool) -> void:
	GameState.settings.show_fps = on


func _on_sensitivity_changed(value: float) -> void:
	GameState.settings.mouse_sensitivity = value
	sensitivity_label.text = "Mouse sensitivity: %.4f" % value


func _on_invert_toggled(on: bool) -> void:
	GameState.settings.invert_mouse_y = on


func _on_shadows_toggled(on: bool) -> void:
	GameState.settings.shadows = on


func _on_fog_toggled(on: bool) -> void:
	GameState.settings.fog = on


func _on_day_night_toggled(on: bool) -> void:
	GameState.settings.day_night = on


func _on_weather_toggled(on: bool) -> void:
	GameState.settings.weather = on


func _on_time_speed_changed(value: float) -> void:
	GameState.settings.time_speed = value
	time_speed_label.text = "Speed ​​of time: %.2fx" % value


func finish_options() -> void:
	GameState.save_settings()
	show_screen("title")
