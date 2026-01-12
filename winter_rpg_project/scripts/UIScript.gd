extends CanvasLayer

# UI elements
@onready var health_bar = $HUDBackground/HealthBar
@onready var health_label = $HUDBackground/HealthLabel
@onready var level_label = $HUDBackground/LevelLabel
@onready var exp_bar = $HUDBackground/ExperienceBar
@onready var weather_label = $HUDBackground/WeatherLabel
@onready var location_label = $HUDBackground/LocationLabel
@onready var time_label = $HUDBackground/TimeLabel

# References to game systems
var player: CharacterBody2D
var weather_system: WeatherSystem

func _ready():
	hide()  # Hide initially until connected to game systems

func connect_to_player(p):
	player = p
	update_ui()
	show()

func connect_to_weather_system(ws):
	weather_system = ws
	if ws:
		update_weather_display()

func update_ui():
	if player:
		# This would be called when player stats change
		update_health()
		update_level()
		update_experience()

func update_health():
	if player and has_method("_get_player_health"):
		var current_health = player.health
		var max_health = player.max_health
		
		health_bar.max_value = max_health
		health_bar.value = current_health
		health_label.text = "Health: " + str(current_health) + "/" + str(max_health)

func update_level():
	if player:
		level_label.text = "Level: " + str(player.level)

func update_experience():
	if player:
		exp_bar.max_value = player.experience_for_next_level
		exp_bar.value = player.experience

func update_weather_display():
	if weather_system:
		weather_label.text = "Weather: " + weather_system.get_weather_description()

func update_location(location: String):
	location_label.text = "Location: " + location

func update_time(time_info: String):
	time_label.text = time_info

# Call this method to refresh all UI elements
func refresh_all():
	update_health()
	update_level()
	update_experience()
	update_weather_display()