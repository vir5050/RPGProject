extends Node2D

# Weather system for the winter RPG
enum WeatherType { CLEAR, SNOWY, BLIZZARD, SLEET }
var current_weather: WeatherType = WeatherType.SNOWY
var weather_timer: Timer
var temperature: float = -5.0  # Temperature in Celsius

signal weather_changed(new_weather: WeatherType)

func _ready():
	setup_weather_system()

func setup_weather_system():
	# Create timer to change weather periodically
	weather_timer = Timer.new()
	weather_timer.wait_time = 30.0  # Change weather every 30 seconds for testing
	weather_timer.timeout.connect(change_weather)
	add_child(weather_timer)
	weather_timer.start()
	
	# Initially apply the current weather
	apply_weather_effect(current_weather)

func change_weather():
	# Randomly select a new weather type
	var possible_weathers = [WeatherType.CLEAR, WeatherType.SNOWY, WeatherType.BLIZZARD]
	var new_weather = possible_weathers[randi() % possible_weathers.size()]
	
	if new_weather != current_weather:
		current_weather = new_weather
		apply_weather_effect(current_weather)
		weather_changed.emit(current_weather)
	
	# Reset timer with new random time
	weather_timer.wait_time = randf_range(20.0, 60.0)
	weather_timer.start()

func apply_weather_effect(weather: WeatherType):
	match weather:
		WeatherType.CLEAR:
			temperature = 0.0
			modulate = Color(1, 1, 1, 1)  # Normal lighting
			print("Weather changed to: Clear")
		WeatherType.SNOWY:
			temperature = -5.0
			modulate = Color(0.9, 0.95, 1, 1)  # Slightly blue tint
			print("Weather changed to: Snowy")
		WeatherType.BLIZZARD:
			temperature = -15.0
			modulate = Color(0.7, 0.8, 1, 1)  # More blue tint for blizzard
			print("Weather changed to: Blizzard")
		WeatherType.SLEET:
			temperature = -2.0
			modulate = Color(0.85, 0.9, 1, 1)
			print("Weather changed to: Sleet")

# Function to get weather description
func get_weather_description() -> String:
	match current_weather:
		WeatherType.CLEAR:
			return "Clear skies"
		WeatherType.SNOWY:
			return "Gentle snowfall"
		WeatherType.BLIZZARD:
			return "Heavy blizzard"
		WeatherType.SLEET:
			return "Sleet storm"
		_:
			return "Unknown weather"

# Function to update player based on weather conditions
func affect_player(player: CharacterBody2D):
	# In a full implementation, this would apply effects like slowing movement in blizzards
	# or reducing visibility, etc.
	
	# For now, just print the effect
	if current_weather == WeatherType.BLIZZARD:
		print("Blizzard makes movement difficult!")
	elif current_weather == WeatherType.SLEET:
		print("Sleet creates slippery conditions!")

# Function to check if weather affects gameplay
func does_weather_affect_gameplay() -> bool:
	return current_weather == WeatherType.BLIZZARD || current_weather == WeatherType.SLEET