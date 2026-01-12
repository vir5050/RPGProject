class_name DialogueUI extends Control

@onready var speaker_label: Label = %SpeakerLabel
@onready var dialogue_text: RichTextLabel = %DialogueText
@onready var options_container: VBoxContainer = %OptionsContainer

var dialogue_system: DialogueSystem
var inventory_system: InventorySystem
var quest_system: QuestSystem
var option_buttons: Array[Button] = []

func _ready():
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed():
	if visible:
		update_dialogue_display()

func set_dialogue_system(ds: DialogueSystem, inv_sys: InventorySystem = null, qs: QuestSystem = null):
	dialogue_system = ds
	inventory_system = inv_sys
	quest_system = qs
	update_dialogue_display()

func update_dialogue_display():
	if dialogue_system and dialogue_system.is_dialogue_active():
		var current_node = dialogue_system.get_current_node()
		if current_node:
			speaker_label.text = current_node.character_name
			dialogue_text.text = current_node.text
			
			# Очищаем предыдущие кнопки
			for button in option_buttons:
				button.queue_free()
			option_buttons.clear()
			
			# Получаем доступные варианты ответа
			var options = dialogue_system.get_current_options(inventory_system, quest_system)
			for i in range(options.size()):
				var option = options[i]
				var button = Button.new()
				button.text = option.text
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				
				# Сохраняем индекс варианта в пользовательских данных кнопки
				button.set_meta("option_index", i)
				button.pressed.connect(_on_option_selected.bind(button))
				
				options_container.add_child(button)
				option_buttons.append(button)
	else:
		hide()

func _on_option_selected(button: Button):
	var option_index = button.get_meta("option_index")
	if dialogue_system.select_option(option_index, inventory_system, quest_system):
		# Если переход успешен, обновляем отображение
		update_dialogue_display()
	else:
		# Если это конечный узел, закрываем диалог
		dialogue_system.end_dialogue()
		hide()

func start_dialogue(dialogue_id: String) -> bool:
	if dialogue_system:
		if dialogue_system.start_dialogue(dialogue_id):
			show()
			update_dialogue_display()
			return true
	return false

func toggle_visibility():
	if visible:
		hide()
	else:
		show()
		update_dialogue_display()