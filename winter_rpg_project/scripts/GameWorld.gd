extends Node2D

# Game world variables
var player: CharacterBody2D
var winter_effects: Node2D
var quest_system: QuestSystem
var weather_system: WeatherSystem
var ui: CanvasLayer

func _ready():
	# Initialize the game world
	initialize_quest_system()
	create_winter_environment()
	spawn_player()
	add_winter_effects()
	add_weather_system()
	add_ui()
	
	# Connect player to other systems if needed
	if player and player.has_signal("quest_received"):
		pass  # We'll connect signals if we add them to the player

func add_weather_system():
	# Add weather system to the scene
	var weather_script = load("res://scripts/WeatherSystem.gd")
	weather_system = weather_script.new()
	weather_system.name = "WeatherSystem"
	add_child(weather_system)
	
	# Connect to weather changes if needed
	weather_system.weather_changed.connect(_on_weather_changed)

func _on_weather_changed(weather_type):
	# React to weather changes
	print("Weather has changed to: ", WeatherSystem.WeatherType.keys()[weather_type])

func add_ui():
	# Load and add the UI to the scene
	var ui_scene = load("res://scenes/UI.tscn")
	ui = ui_scene.instantiate()
	add_child(ui)
	
	# Connect UI to player and weather system
	if player:
		ui.connect_to_player(player)
	if weather_system:
		ui.connect_to_weather_system(weather_system)

func initialize_quest_system():
	# Create and setup the quest system
	quest_system = QuestSystem.new()
	quest_system.name = "QuestSystem"
	add_child(quest_system)

func create_winter_environment():
	# Create a simple winter environment
	var background = Sprite2D.new()
	background.name = "Background"
	background.texture = create_snowy_background()
	background.centered = false
	add_child(background)

	# Create some winter objects (trees, etc.)
	for i in range(5):
		var tree = Sprite2D.new()
		tree.name = "Tree_" + str(i)
		tree.texture = create_tree_texture()
		tree.position = Vector2(randf_range(-400, 400), randf_range(-200, 200))
		add_child(tree)

func spawn_player():
	# Create player character
	var packed_scene = preload("res://scenes/Main.tscn")
	player = packed_scene.instantiate()
	player.name = "Player"
	player.position = Vector2(0, 0)
	add_child(player)
	
	# If player has method to set quest system, call it
	if player.has_method("set_quest_system"):
		player.set_quest_system(quest_system)

func add_winter_effects():
	# Add winter effects to the scene
	var winter_effects_script = load("res://scripts/WinterEffects.gd")
	winter_effects = winter_effects_script.new()
	winter_effects.name = "WinterEffects"
	add_child(winter_effects)

# Helper function to create a snowy background texture
func create_snowy_background() -> ImageTexture:
	var image = Image.create(1024, 600, false, Image.FORMAT_RGBA8)
	
	# Fill with light blue sky color
	for x in range(1024):
		for y in range(600):
			# Sky gradient
			var sky_color = Color(
				lerp(0.7, 0.9, float(y)/600),
				lerp(0.8, 1.0, float(y)/600),
				lerp(1.0, 1.0, float(y)/600)
			)
			image.set_pixel(x, y, sky_color)
	
	# Add some ground
	for x in range(1024):
		for y in range(550, 600):
			# Snowy ground
			var ground_color = Color.WHITE
			if randf() < 0.3:  # Some variation in snow
				ground_color = Color(0.9, 0.9, 1.0)
			image.set_pixel(x, y, ground_color)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

# Helper function to create a simple tree texture
func create_tree_texture() -> ImageTexture:
	var image = Image.create(64, 128, false, Image.FORMAT_RGBA8)
	
	# Tree trunk
	for x in range(28, 36):
		for y in range(90, 128):
			image.set_pixel(x, y, Color.BROWN)
	
	# Snowy tree top
	for x in range(10, 54):
		for y in range(20, 90):
			if distance_to_point(x, y, 32, 40) < 25:
				if randf() < 0.7:
					image.set_pixel(x, y, Color.GREEN)  # Tree foliage
				else:
					image.set_pixel(x, y, Color.WHITE)  # Snow on tree
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

# Helper function to calculate distance
func distance_to_point(x, y, center_x, center_y):
	return sqrt(pow(x - center_x, 2) + pow(y - center_y, 2))