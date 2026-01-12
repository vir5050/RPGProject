class_name InventoryUI extends Control

@onready var items_container: GridContainer = %ItemsContainer
@onready var close_button: Button = %CloseButton

var inventory_system: InventorySystem
var item_buttons: Array[Button] = []

func _ready():
	close_button.pressed.connect(hide)
	visibility_changed.connect(_on_visibility_changed)
	
func _on_visibility_changed():
	if visible:
		update_inventory_display()

func set_inventory_system(inv_system: InventorySystem):
	inventory_system = inv_system
	update_inventory_display()

func update_inventory_display():
	# Удаляем старые кнопки
	for button in item_buttons:
		button.queue_free()
	item_buttons.clear()
	
	# Создаем новые кнопки для каждого слота инвентаря
	if inventory_system != null:
		for i in range(inventory_system.slots.size()):
			var slot = inventory_system.slots[i]
			var button = Button.new()
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.size_flags_vertical = Control.SIZE_EXPAND_FILL
			
			if slot.item != null:
				button.text = slot.item.name + "\n" + str(slot.count)
				# Если у предмета есть иконка, можно установить её
				# button.icon = slot.item.icon
			else:
				button.text = "Empty"
				button.disabled = true
			
			items_container.add_child(button)
			item_buttons.append(button)

func toggle_visibility():
	if visible:
		hide()
	else:
		show()
		update_inventory_display()