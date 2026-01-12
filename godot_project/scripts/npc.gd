class_name NPC extends Interactable

var npc_name: String = "NPC"
var current_dialogue: DialogueSystem.Dialogue
var dialogue_system: DialogueSystem
var quest_giver: bool = false
var assigned_quest: String = ""

func _ready():
	interaction_text = "Talk to " + npc_name + " (E)"
	
	# Инициализируем систему диалогов
	dialogue_system = DialogueSystem.new()

func _on_interact(user):
	if user is Player:
		start_dialogue(user)

func start_dialogue(player):
	# Проверяем, есть ли у NPC диалог
	if current_dialogue:
		# Запускаем систему диалогов
		var dialogue_started = dialogue_system.start_dialogue(current_dialogue.id)
		if dialogue_started:
			# Отправляем сигнал о начале диалога
			print(npc_name + " started dialogue with player")
			
			# Показываем UI диалога
			show_dialogue_ui(player)

func show_dialogue_ui(player):
	# Находим UI диалога в сцене и показываем его
	var dialogue_ui = find_dialogue_ui()
	if dialogue_ui:
		dialogue_ui.show_dialogue(dialogue_system.get_current_node(), dialogue_system.get_current_options())
		dialogue_ui.dialogue_finished.connect(_on_dialogue_finished)

func find_dialogue_ui():
	# Ищем UI диалога в сцене
	var root = get_tree().root
	var dialogue_ui = root.find_child("DialogueUI", true, false)
	return dialogue_ui if dialogue_ui else null

func _on_dialogue_finished():
	# Диалог завершен, можно выполнять дополнительные действия
	print("Dialogue with " + npc_name + " finished")

func set_dialogue(dialogue: DialogueSystem.Dialogue):
	current_dialogue = dialogue
	if dialogue and dialogue.id != "":
		dialogue_system.add_dialogue(dialogue)

func give_quest_if_applicable(player):
	# Если этот NPC раздает квесты
	if quest_giver and assigned_quest != "":
		# Логика выдачи квеста игроку
		if player.has_method("accept_quest"):
			# Предполагаем, что у игрока есть система квестов
			pass

# Метод для установки имени NPC
func set_npc_name(name: String):
	npc_name = name
	interaction_text = "Talk to " + npc_name + " (E)"

# Метод для получения имени NPC
func get_npc_name() -> String:
	return npc_name