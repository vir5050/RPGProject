class_name QuestSystem extends Resource

# Статус квеста
enum QuestStatus { NOT_STARTED, IN_PROGRESS, COMPLETED, FAILED }

# Класс для описания квеста
class Quest:
	var id: String
	var title: String
	var description: String
	var status: QuestStatus
	var objectives: Array[QuestObjective]
	
	func _init(p_id: String, p_title: String, p_description: String):
		id = p_id
		title = p_title
		description = p_description
		status = QuestStatus.NOT_STARTED
		objectives = []

# Класс для описания цели квеста
class QuestObjective:
	var description: String
	var current_amount: int
	var target_amount: int
	var is_completed: bool
	
	func _init(p_description: String, p_target_amount: int = 1):
		description = p_description
		target_amount = p_target_amount
		current_amount = 0
		is_completed = false
	
	func update_progress(amount: int = 1):
		if not is_completed:
			current_amount = min(current_amount + amount, target_amount)
			if current_amount >= target_amount:
				is_completed = true

# Основной класс системы квестов
var active_quests: Dictionary # id квеста -> экземпляр квеста
var completed_quests: Array[String]

func _init():
	active_quests = {}
	completed_quests = []

# Принятие нового квеста
func accept_quest(quest: Quest):
	if not active_quests.has(quest.id):
		active_quests[quest.id] = quest
		quest.status = QuestStatus.IN_PROGRESS
		print("Quest accepted: ", quest.title)

# Обновление прогресса цели квеста
func update_objective(quest_id: String, objective_idx: int, amount: int = 1):
	if active_quests.has(quest_id):
		var quest = active_quests[quest_id]
		if objective_idx < quest.objectives.size():
			var objective = quest.objectives[objective_idx]
			objective.update_progress(amount)
			
			# Проверяем, завершены ли все цели квеста
			var all_objectives_completed = true
			for obj in quest.objectives:
				if not obj.is_completed:
					all_objectives_completed = false
					break
			
			if all_objectives_completed:
				quest.status = QuestStatus.COMPLETED
				completed_quests.append(quest.id)
				print("Quest completed: ", quest.title)
				
				# Удаляем из активных квестов
				active_quests.erase(quest.id)

# Получение статуса квеста
func get_quest_status(quest_id: String) -> QuestStatus:
	if active_quests.has(quest_id):
		return active_quests[quest_id].status
	elif completed_quests.find(quest_id) != -1:
		return QuestStatus.COMPLETED
	else:
		return QuestStatus.NOT_STARTED

# Получение всех активных квестов
func get_active_quests() -> Array[Quest]:
	var quests: Array[Quest] = []
	for quest in active_quests.values():
		quests.append(quest)
	return quests