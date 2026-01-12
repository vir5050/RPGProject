class_name SaveSystem extends Resource

# Метод для сохранения данных игры
static func save_game(data: Dictionary, filename: String = "savegame") -> bool:
	var save_data = FileAccess.open("user://" + filename + ".sav", FileAccess.WRITE)
	if save_data:
		save_data.store_string(JSON.stringify(data))
		save_data.close()
		print("Game saved to: user://", filename, ".sav")
		return true
	else:
		print("Error opening save file for writing!")
		return false

# Метод для загрузки данных игры
static func load_game(filename: String = "savegame") -> Dictionary:
	var save_data = FileAccess.open("user://" + filename + ".sav", FileAccess.READ)
	if save_data:
		var json_string = save_data.get_as_text()
		save_data.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK and json.data is Dictionary:
			print("Game loaded from: user://", filename, ".sav")
			return json.data
		else:
			print("Error parsing save data!")
			return {}
	else:
		print("No save file found at: user://", filename, ".sav")
		return {}

# Метод для сохранения состояния игрока
static func save_player_state(player_node: Node) -> Dictionary:
	var player_data = {
		"position": player_node.global_position,
		"rotation": player_node.rotation,
		"health": player_node.health.current_health if player_node.has_method("get_health") else null,
		"inventory": null,  # Будет реализовано ниже
		"quests": null      # Будет реализовано ниже
	}
	return player_data

# Метод для загрузки состояния игрока
static func load_player_state(player_node: Node, player_data: Dictionary):
	if player_data.has("position"):
		player_node.global_position = player_data.position
	if player_data.has("rotation"):
		player_node.rotation = player_data.rotation
	# Загрузка других параметров будет реализована в соответствующих системах

# Полный метод сохранения игры
static func save_full_game(player_node: Node, inventory_system: InventorySystem, quest_system: QuestSystem) -> bool:
	var game_data = {
		"player": save_player_state(player_node),
		"inventory": serialize_inventory(inventory_system),
		"quests": serialize_quests(quest_system)
	}
	return save_game(game_data)

# Полный метод загрузки игры
static func load_full_game(player_node: Node, inventory_system: InventorySystem, quest_system: QuestSystem) -> void:
	var game_data = load_game()
	if game_data.is_empty():
		return
	
	load_player_state(player_node, game_data.player)
	
	if game_data.has("inventory"):
		deserialize_inventory(inventory_system, game_data.inventory)
	
	if game_data.has("quests"):
		deserialize_quests(quest_system, game_data.quests)

# Сериализация инвентаря
static func serialize_inventory(inventory_system: InventorySystem) -> Array:
	var serialized_slots = []
	for slot in inventory_system.slots:
		if slot.item != null:
			serialized_slots.append({
				"item_id": slot.item.id,
				"count": slot.count
			})
		else:
			serialized_slots.append(null)
	return serialized_slots

# Десериализация инвентаря
static func deserialize_inventory(inventory_system: InventorySystem, serialized_data: Array):
	for i in range(min(serialized_data.size(), inventory_system.slots.size())):
		var slot_data = serialized_data[i]
		if slot_data != null:
			# Здесь нужно будет найти реальный объект предмета по ID
			# Для простоты пока пропустим эту часть
			pass

# Сериализация квестов
static func serialize_quests(quest_system: QuestSystem) -> Dictionary:
	var active_quests_data = {}
	for quest_id in quest_system.active_quests:
		var quest = quest_system.active_quests[quest_id]
		var objectives_data = []
		for objective in quest.objectives:
			objectives_data.append({
				"description": objective.description,
				"current_amount": objective.current_amount,
				"target_amount": objective.target_amount,
				"is_completed": objective.is_completed
			})
		active_quests_data[quest_id] = {
			"title": quest.title,
			"description": quest.description,
			"status": quest.status,
			"objectives": objectives_data
		}
	
	return {
		"active_quests": active_quests_data,
		"completed_quests": quest_system.completed_quests
	}

# Десериализация квестов
static func deserialize_quests(quest_system: QuestSystem, serialized_data: Dictionary):
	# В реальном проекте здесь должна быть логика восстановления квестов из сохраненных данных
	# Для простоты пока пропустим эту часть
	pass