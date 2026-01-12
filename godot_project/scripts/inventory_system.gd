class_name InventorySystem extends Resource

# Определение типа предмета
enum ItemType { WEAPON, ARMOR, CONSUMABLE, QUEST_ITEM }

# Класс для описания предмета
class Item:
	var id: String
	var name: String
	var description: String
	var item_type: ItemType
	var icon: Texture2D
	var max_stack: int
	
	func _init(p_id: String, p_name: String, p_description: String, p_item_type: ItemType, p_icon: Texture2D = null, p_max_stack: int = 1):
		id = p_id
		name = p_name
		description = p_description
		item_type = p_item_type
		icon = p_icon
		max_stack = p_max_stack

# Класс для слота инвентаря
class InventorySlot:
	var item: Item
	var count: int = 0
	
	func _init(p_item: Item = null, p_count: int = 0):
		item = p_item
		count = p_count

# Основной класс системы инвентаря
var slots: Array[InventorySlot]
var max_slots: int

func _init(p_max_slots: int = 20):
	max_slots = p_max_slots
	slots = []
	for i in range(max_slots):
		slots.append(InventorySlot.new())

# Добавление предмета в инвентарь
func add_item(item: Item, count: int = 1) -> bool:
	# Проверяем, есть ли уже такой предмет в инвентаре (для стакающихся предметов)
	if item.max_stack > 1:
		for slot in slots:
			if slot.item != null and slot.item.id == item.id and slot.count < slot.item.max_stack:
				var available_space = slot.item.max_stack - slot.count
				var to_add = min(count, available_space)
				slot.count += to_add
				count -= to_add
				
				if count <= 0:
					return true
	
	# Ищем пустой слот для добавления предмета
	for slot in slots:
		if slot.item == null:
			slot.item = item
			slot.count = min(count, item.max_stack)
			count -= slot.count
			
			if count <= 0:
				return true
	
	# Если не удалось добавить все предметы
	return false

# Удаление предмета из инвентаря
func remove_item(item_id: String, count: int = 1) -> bool:
	var removed = 0
	for slot in slots:
		if slot.item != null and slot.item.id == item_id:
			var to_remove = min(count - removed, slot.count)
			slot.count -= to_remove
			removed += to_remove
			
			if slot.count <= 0:
				slot.item = null
				slot.count = 0
			
			if removed >= count:
				return true
	
	return removed == count

# Получение количества предметов определенного типа
func get_item_count(item_id: String) -> int:
	var count = 0
	for slot in slots:
		if slot.item != null and slot.item.id == item_id:
			count += slot.count
	return count

# Проверка наличия предмета
func has_item(item_id: String, count: int = 1) -> bool:
	return get_item_count(item_id) >= count