class_name Inventory
extends Resource

# Inventory system for the RPG game
@export var max_slots: int = 10
@export var items: Array[ItemData] = []

# Signal emitted when inventory changes
signal inventory_changed

func _init():
	items.resize(max_slots)
	for i in range(max_slots):
		items[i] = ItemData.new()

# Add item to inventory
func add_item(item: ItemData) -> bool:
	for i in range(max_slots):
		if items[i].item_id == "":
			items[i] = item.duplicate()
			inventory_changed.emit()
			return true
	return false  # Inventory is full

# Remove item from inventory
func remove_item(slot_index: int) -> bool:
	if slot_index >= 0 and slot_index < max_slots:
		if items[slot_index].item_id != "":
			items[slot_index] = ItemData.new()
			inventory_changed.emit()
			return true
	return false

# Get item from specific slot
func get_item(slot_index: int) -> ItemData:
	if slot_index >= 0 and slot_index < max_slots:
		return items[slot_index]
	return ItemData.new()

# Check if inventory has space
func has_space() -> bool:
	for item in items:
		if item.item_id == "":
			return true
	return false

# Get number of used slots
func get_used_slots() -> int:
	var count = 0
	for item in items:
		if item.item_id != "":
			count += 1
	return count


# Item data class
class ItemData:
	var item_id: String = ""
	var item_name: String = ""
	var item_description: String = ""
	var item_icon: Texture2D = null
	var stack_size: int = 1
	var current_stack: int = 1
	
	func _init(id: String = "", name: String = "", description: String = "", icon: Texture2D = null):
		item_id = id
		item_name = name
		item_description = description
		item_icon = icon
	
	func duplicate() -> ItemData:
		var new_item = ItemData.new()
		new_item.item_id = item_id
		new_item.item_name = item_name
		new_item.item_description = item_description
		new_item.item_icon = item_icon
		new_item.stack_size = stack_size
		new_item.current_stack = current_stack
		return new_item