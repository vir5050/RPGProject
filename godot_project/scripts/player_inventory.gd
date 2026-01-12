class_name PlayerInventory extends Node

signal inventory_changed
signal item_added(item, count)
signal item_removed(item_id, count)
signal inventory_full

var inventory_system: InventorySystem
var equipped_items: Dictionary  # slot_name -> item

func _ready():
	inventory_system = InventorySystem.new(30)  # 30 слотов в инвентаре
	equipped_items = {}

func add_item(item: InventorySystem.Item, count: int = 1) -> bool:
	var success = inventory_system.add_item(item, count)
	if success:
		emit_signal("item_added", item, count)
		emit_signal("inventory_changed")
	else:
		emit_signal("inventory_full")
	
	return success

func remove_item(item_id: String, count: int = 1) -> bool:
	var success = inventory_system.remove_item(item_id, count)
	if success:
		emit_signal("item_removed", item_id, count)
		emit_signal("inventory_changed")
	
	return success

func get_item_count(item_id: String) -> int:
	return inventory_system.get_item_count(item_id)

func has_item(item_id: String, count: int = 1) -> bool:
	return inventory_system.has_item(item_id, count)

func equip_item(item: InventorySystem.Item, slot: String) -> bool:
	if is_valid_equipment_slot(slot) and item_matches_slot_type(item, slot):
		# Сначала снимаем предыдущий предмет с этого слота
		if equipped_items.has(slot):
			var previous_item = equipped_items[slot]
			# Возвращаем предыдущий предмет обратно в инвентарь
			add_item(previous_item)
		
		# Экипируем новый предмет
		equipped_items[slot] = item
		remove_item(item.id, 1)  # Убираем предмет из инвентаря
		
		emit_signal("inventory_changed")
		return true
	
	return false

func unequip_item(slot: String) -> bool:
	if equipped_items.has(slot):
		var item = equipped_items[slot]
		if add_item(item):  # Возвращаем предмет в инвентарь
			equipped_items.erase(slot)
			emit_signal("inventory_changed")
			return true
	
	return false

func use_item(item_id: String) -> bool:
	var item = find_item_in_inventory(item_id)
	if item:
		match item.item_type:
			InventorySystem.ItemType.CONSUMABLE:
				return use_consumable(item)
			InventorySystem.ItemType.WEAPON:
				return equip_item(item, "weapon")
			InventorySystem.ItemType.ARMOR:
				return equip_armor(item)
			_:
				return false
	
	return false

func use_consumable(consumable: InventorySystem.Item) -> bool:
	# Используем расходник и удаляем его из инвентаря
	if remove_item(consumable.id, 1):
		apply_consumable_effect(consumable)
		return true
	return false

func apply_consumable_effect(consumable: InventorySystem.Item):
	# Применяем эффект расходника
	# В реальном проекте здесь будет логика применения эффектов
	match consumable.id:
		"health_potion":
			# Пример: увеличение здоровья игрока
			if get_parent() is Player:
				var player = get_parent() as Player
				player.heal(30)
		"stamina_potion":
			# Пример: восстановление выносливости
			if get_parent() is Player:
				var player = get_parent() as Player
				player.recover_stamina(30)

func equip_armor(armor: InventorySystem.Item) -> bool:
	var slot = get_armor_slot_type(armor)
	if slot:
		return equip_item(armor, slot)
	return false

func get_armor_slot_type(armor: InventorySystem.Item) -> String:
	# Определяем тип слота брони по свойствам предмета
	# Это упрощенная реализация
	if armor.name.to_lower().contains("helmet") or armor.name.to_lower().contains("cap"):
		return "head"
	elif armor.name.to_lower().contains("chest") or armor.name.to_lower().contains("armor"):
		return "chest"
	elif armor.name.to_lower().contains("leg") or armor.name.to_lower().contains("pants"):
		return "legs"
	elif armor.name.to_lower().contains("boot") or armor.name.to_lower().contains("shoe"):
		return "feet"
	elif armor.name.to_lower().contains("glove") or armor.name.to_lower().contains("gauntlet"):
		return "hands"
	return ""

func is_valid_equipment_slot(slot: String) -> bool:
	var valid_slots = ["weapon", "shield", "head", "chest", "legs", "feet", "hands"]
	return valid_slots.has(slot)

func item_matches_slot_type(item: InventorySystem.Item, slot: String) -> bool:
	match slot:
		"weapon":
			return item.item_type == InventorySystem.ItemType.WEAPON
		"shield":
			return item.item_type == InventorySystem.ItemType.ARMOR and item.name.to_lower().contains("shield")
		"head", "chest", "legs", "feet", "hands":
			return item.item_type == InventorySystem.ItemType.ARMOR
		_:
			return false

func find_item_in_inventory(item_id: String) -> InventorySystem.Item:
	# Ищем предмет в инвентаре по ID
	for slot in inventory_system.slots:
		if slot.item and slot.item.id == item_id:
			return slot.item
	return null

func get_equipped_item(slot: String) -> InventorySystem.Item:
	if equipped_items.has(slot):
		return equipped_items[slot]
	return null

func get_all_equipped_items() -> Dictionary:
	return equipped_items.duplicate()

func get_inventory_items() -> Array:
	# Возвращаем все предметы в инвентаре
	var items = []
	for slot in inventory_system.slots:
		if slot.item:
			items.append({"item": slot.item, "count": slot.count})
	return items

func add_items_bulk(items_data: Array):
	# Добавляем несколько предметов за раз
	for item_data in items_data:
		if item_data.has("item") and item_data.has("count"):
			add_item(item_data.item, item_data.count)

func get_equipment_stats() -> Dictionary:
	# Возвращаем бонусы от экипированного снаряжения
	var stats_bonus = {
		"melee_attack": 0,
		"magic_attack": 0,
		"defense": 0,
		"poise": 0
	}
	
	for item in equipped_items.values():
		# В реальном проекте здесь будет логика получения бонусов от предметов
		# В этой реализации просто возвращаем базовые значения
		if item.item_type == InventorySystem.ItemType.WEAPON:
			stats_bonus.melee_attack += 5
		elif item.item_type == InventorySystem.ItemType.ARMOR:
			stats_bonus.defense += 3
	
	return stats_bonus

func serialize() -> Dictionary:
	var data = {}
	data.equipped_items = {}
	
	# Сохраняем информацию о экипированных предметах
	for slot in equipped_items:
		data.equipped_items[slot] = equipped_items[slot].id
	
	# Сохраняем инвентарь
	var inventory_slots = []
	for slot in inventory_system.slots:
		if slot.item:
			inventory_slots.append({
				"item_id": slot.item.id,
				"count": slot.count
			})
		else:
			inventory_slots.append(null)
	
	data.inventory_slots = inventory_slots
	return data

func deserialize(data: Dictionary):
	if data.has("equipped_items"):
		# В реальной реализации здесь нужно восстановить предметы по ID
		# Пока оставляем пустым
		pass
	
	if data.has("inventory_slots") and data.inventory_slots is Array:
		# В реальной реализации здесь нужно восстановить инвентарь
		# Пока оставляем пустым
		pass