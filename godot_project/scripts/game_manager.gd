class_name GameManager extends Node

# Глобальные игровые системы
var inventory_system: InventorySystem
var quest_system: QuestSystem
var combat_system: CombatSystem
var save_system: SaveSystem
var dialogue_system: DialogueSystem

# UI элементы
@onready var inventory_ui: InventoryUI = $"../InventoryUI"
@onready var quests_ui: QuestsUI = $"../QuestsUI"
@onready var settings_ui: SettingsUI = $"../SettingsUI"
@onready var dialogue_ui: DialogueUI = $"../DialogueUI"

func _ready():
	initialize_game_systems()
	setup_input_handling()
	
	# Подключаем UI элементы к игровым системам
	if inventory_ui:
		inventory_ui.set_inventory_system(inventory_system)
	
	if quests_ui:
		quests_ui.set_quest_system(quest_system)
	
	if dialogue_ui:
		dialogue_ui.set_dialogue_system(dialogue_system, inventory_system, quest_system)

func initialize_game_systems():
	inventory_system = InventorySystem.new(20)
	quest_system = QuestSystem.new()
	combat_system = CombatSystem.new()
	# save_system - статический класс, не нуждается в инициализации
	dialogue_system = DialogueSystem.new()
	
	# Пример добавления тестового квеста
	var test_quest = QuestSystem.Quest.new("test_quest", "Test Quest", "This is a test quest to demonstrate the system.")
	test_quest.objectives.append(QuestSystem.QuestObjective.new("Collect 5 items", 5))
	quest_system.accept_quest(test_quest)

func setup_input_handling():
	InputMap.add_action("ui_inventory")
	var inventory_input_event = InputEventKey.new()
	inventory_input_event.keycode = KEY_I
	InputMap.action_add_event("ui_inventory", inventory_input_event)
	
	InputMap.add_action("ui_quests")
	var quests_input_event = InputEventKey.new()
	quests_input_event.keycode = KEY_J
	InputMap.action_add_event("ui_quests", quests_input_event)
	
	InputMap.add_action("ui_dialogue")
	var dialogue_input_event = InputEventKey.new()
	dialogue_input_event.keycode = KEY_K
	InputMap.action_add_event("ui_dialogue", dialogue_input_event)
	
	InputMap.add_action("ui_save")
	var save_input_event = InputEventKey.new()
	save_input_event.keycode = KEY_F5
	InputMap.action_add_event("ui_save", save_input_event)
	
	InputMap.add_action("ui_load")
	var load_input_event = InputEventKey.new()
	load_input_event.keycode = KEY_F9
	InputMap.action_add_event("ui_load", load_input_event)

func _input(event):
	if event.is_action_pressed("ui_inventory"):
		if inventory_ui:
			inventory_ui.toggle_visibility()
	
	if event.is_action_pressed("ui_quests"):
		if quests_ui:
			quests_ui.toggle_visibility()
	
	if event.is_action_pressed("ui_dialogue"):
		if dialogue_ui:
			dialogue_ui.toggle_visibility()
	
	if event.is_action_pressed("ui_save"):
		if get_parent().has_node("Player"):
			var player_node = get_parent().get_node("Player")
			SaveSystem.save_full_game(player_node, inventory_system, quest_system)
	
	if event.is_action_pressed("ui_load"):
		if get_parent().has_node("Player"):
			var player_node = get_parent().get_node("Player")
			SaveSystem.load_full_game(player_node, inventory_system, quest_system)

func _process(delta):
	# Обработка основной игровой логики
	pass