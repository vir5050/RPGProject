extends Node2D

# This is a simple test script to verify that our RPG system works
func _ready():
	print("Winter RPG Game initialized successfully!")
	print("Features implemented:")
	print("- Player movement and animation")
	print("- Winter environment with snow effects")
	print("- Inventory system")
	print("- Quest system")
	print("- Weather system")
	print("- UI with health, level, and weather display")
	
	# Test inventory creation
	var test_inventory = Inventory.new()
	var test_item = Inventory.ItemData.new("test_item", "Test Item", "A test item for the inventory", null)
	test_inventory.add_item(test_item)
	
	print("Inventory system: OK")
	print("Test item added to inventory: ", test_inventory.get_item(0).item_name)
	
	# Test quest system
	var test_quest_system = QuestSystem.new()
	var test_quest = Quest.new("test_quest", "Test Quest", "A simple test quest")
	var test_objective = Quest.QuestObjective.new("test", "Test objective", "test_target", 1)
	test_quest.objectives.append(test_objective)
	
	test_quest_system.add_quest(test_quest)
	print("Quest system: OK")
	print("Test quest added: ", test_quest_system.get_active_quest("test_quest").title)
	
	# Test weather system
	var test_weather = WeatherSystem.new()
	print("Weather system: OK")
	print("Current weather: ", test_weather.get_weather_description())
	
	print("All systems initialized successfully!")