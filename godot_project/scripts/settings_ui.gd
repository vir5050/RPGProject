class_name SettingsUI extends Control

@onready var volume_slider: HSlider = %VolumeSlider
@onready var resolution_option_button: OptionButton = %ResolutionOptionButton
@onready var close_button: Button = %CloseButton

func _ready():
	# Устанавливаем обработчики событий
	volume_slider.value_changed.connect(_on_volume_changed)
	close_button.pressed.connect(hide)
	
	# Добавляем разрешения в опцию
	resolution_option_button.add_item("640x480")
	resolution_option_button.add_item("800x600")
	resolution_option_button.add_item("1024x768")
	resolution_option_button.add_item("1280x720")
	resolution_option_button.add_item("1920x1080")
	resolution_option_button.selected = resolution_option_button.get_item_count() - 1  # Устанавливаем последнее разрешение по умолчанию
	
	resolution_option_button.item_selected.connect(_on_resolution_selected)

func _on_volume_changed(value):
	# Изменяем громкость в зависимости от значения слайдера
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))
	print("Volume changed to: ", value)

func _on_resolution_selected(index):
	var resolution_text = resolution_option_button.get_item_text(index)
	var resolution_parts = resolution_text.split("x")
	if resolution_parts.size() == 2:
		var width = int(resolution_parts[0])
		var height = int(resolution_parts[1])
		# Устанавливаем новое разрешение окна
		DisplayServer.window_set_size(Vector2i(width, height))
		print("Resolution changed to: ", width, "x", height)

func toggle_visibility():
	if visible:
		hide()
	else:
		show()