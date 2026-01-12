class_name Interactable extends Area3D

signal interacted(interactable, user)

var interaction_distance: float = 3.0
var can_interact: bool = true
var interaction_text: String = "Press E to interact"

func _ready():
	# Устанавливаем форму детекции по умолчанию
	var collision_shape = CollisionShape3D.new()
	var sphere_shape = SphereShape3D.new()
	sphere_shape.radius = 2.0
	collision_shape.shape = sphere_shape
	add_child(collision_shape)
	collision_shape.owner = self

func interact(user):
	if can_interact:
		emit_signal("interacted", self, user)
		_on_interact(user)

func _on_interact(user):
	# Этот метод переопределяется в дочерних классах
	pass

func get_interaction_text() -> String:
	return interaction_text