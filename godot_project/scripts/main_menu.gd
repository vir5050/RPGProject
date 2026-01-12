class_name MainMenu extends Control

@onready var start_button: Button = %StartButton
@onready var load_button: Button = %LoadButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton

func _ready():
	start_button.pressed.connect(_on_start_pressed)
	load_button.pressed.connect(_on_load_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_start_pressed():
	print("Starting new game...")
	# Загрузка основной сцены игры
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_load_pressed():
	print("Loading game...")
	# Логика загрузки сохранения
	pass

func _on_settings_pressed():
	print("Opening settings...")
	# Открытие окна настроек
	pass

func _on_quit_pressed():
	get_tree().quit()