class_name DialogueSystem extends Resource

# Класс для представления узла диалога
class DialogueNode:
	var id: String
	var character_name: String
	var text: String
	var next_nodes: Array[String]  # ID следующих узлов
	
	func _init(p_id: String, p_character_name: String, p_text: String):
		id = p_id
		character_name = p_character_name
		text = p_text
		next_nodes = []

# Класс для представления варианта ответа
class DialogueOption:
	var text: String
	var next_node_id: String
	var required_quest: String  # Необязательное требование по квесту
	var required_item: String   # Необязательное требование по предмету
	
	func _init(p_text: String, p_next_node_id: String, p_required_quest: String = "", p_required_item: String = ""):
		text = p_text
		next_node_id = p_next_node_id
		required_quest = p_required_quest
		required_item = p_required_item

# Класс для представления диалога
class Dialogue:
	var id: String
	var nodes: Dictionary  # ID узла -> узел диалога
	var options: Dictionary  # ID узла -> массив вариантов ответа
	var starting_node_id: String
	
	func _init(p_id: String):
		id = p_id
		nodes = {}
		options = {}
		starting_node_id = ""

# Основной класс системы диалогов
var dialogues: Dictionary  # ID диалога -> диалог
var current_dialogue: Dialogue = null
var current_node_id: String = ""

func _init():
	dialogues = {}

# Добавление диалога
func add_dialogue(dialogue: Dialogue):
	dialogues[dialogue.id] = dialogue

# Начало диалога
func start_dialogue(dialogue_id: String) -> bool:
	if dialogues.has(dialogue_id):
		current_dialogue = dialogues[dialogue_id]
		current_node_id = current_dialogue.starting_node_id
		return true
	else:
		return false

# Получение текущего узла диалога
func get_current_node() -> DialogueNode:
	if current_dialogue and current_dialogue.nodes.has(current_node_id):
		return current_dialogue.nodes[current_node_id]
	return null

# Получение доступных вариантов ответа для текущего узла
func get_current_options(inventory_system: InventorySystem = null, quest_system: QuestSystem = null) -> Array[DialogueOption]:
	var options_array: Array[DialogueOption] = []
	
	if current_dialogue and current_dialogue.options.has(current_node_id):
		var node_options = current_dialogue.options[current_node_id]
		for option in node_options:
			# Проверяем требования для показа варианта
			var show_option = true
			
			if option.required_quest != "" and quest_system:
				if quest_system.get_quest_status(option.required_quest) == QuestSystem.QuestStatus.NOT_STARTED:
					show_option = false
			if option.required_item != "" and inventory_system:
				if not inventory_system.has_item(option.required_item):
					show_option = false
			
			if show_option:
				options_array.append(option)
	
	return options_array

# Выбор варианта ответа
func select_option(option_index: int, inventory_system: InventorySystem = null, quest_system: QuestSystem = null) -> bool:
	var available_options = get_current_options(inventory_system, quest_system)
	if option_index >= 0 and option_index < available_options.size():
		var selected_option = available_options[option_index]
		current_node_id = selected_option.next_node_id
		return true
	return false

# Проверка, является ли диалог активным
func is_dialogue_active() -> bool:
	return current_dialogue != null and current_node_id != ""

# Завершение текущего диалога
func end_dialogue():
	current_dialogue = null
	current_node_id = ""