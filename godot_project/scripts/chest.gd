class_name Chest extends Interactable

var is_open: bool = false
var items_inside: Array
var opened_sprite: Sprite3D
var closed_sprite: Sprite3D

func _ready():
	interaction_text = "Open Chest (E)"
	items_inside = []
	
	# Создаем визуальное представление сундука
	var mesh_instance = MeshInstance3D.new()
	mesh_instance.mesh = BoxMesh.new()
	mesh_instance.mesh.size = Vector3(1.5, 1.0, 1.0)
	mesh_instance.material_override = preload("res://assets/materials/chest_material.tres") if ResourceLoader.exists("res://assets/materials/chest_material.tres") else null
	add_child(mesh_instance)
	mesh_instance.owner = self

func _on_interact(user):
	if not is_open:
		open_chest(user)
	else:
		close_chest()

func open_chest(user):
	is_open = true
	interaction_text = "Close Chest (E)"
	
	# Вызываем событие открытия сундука
	print("Chest opened!")
	
	# Добавляем предметы в инвентарь пользователя (если это игрок)
	if user.has_method("add_items_to_inventory") and items_inside.size() > 0:
		user.add_items_to_inventory(items_inside)
		items_inside.clear()

func close_chest():
	is_open = false
	interaction_text = "Open Chest (E)"

func add_item(item):
	items_inside.append(item)

func get_items():
	return items_inside.duplicate()