class_name Player extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@onready var camera: Camera3D = $Camera3D
var gravity = Project.get_setting("physics/3d/default_gravity")

func _ready():
	print("Player loaded")
	# Добавляем камеру если её нет
	if not has_node("Camera3D"):
		var new_camera = Camera3D.new()
		new_camera.position = Vector3(0, 2, -5)
		new_camera.rotation = Vector3(0.5, 0, 0)
		add_child(new_camera)

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction = (transform.basis.x * input_dir.x + transform.basis.z * input_dir.y).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
	
func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * 0.01)
		if camera:
			camera.rotation.x = clamp(camera.rotation.x - event.relative.y * 0.01, -PI/2, PI/2)

# Метод для получения здоровья (для системы сохранения)
func get_health():
	if "health" in self:
		return health.current_health
	return null