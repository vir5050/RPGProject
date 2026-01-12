class_name Player extends CharacterBody3D

signal health_changed(current_value, max_value)
signal stamina_changed(current_value, max_value)
signal player_died

const WALK_SPEED = 4.0
const RUN_SPEED = 8.0
const JUMP_VELOCITY = 6.0
const SPRINT_COST = 5.0  # Стоимость спринта в секунду
const ROLL_DISTANCE = 3.0
const ROLL_DURATION = 0.5
const AIM_SENSITIVITY = 0.005

@onready var camera: Camera3D = $Camera3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_area: Area3D = $DetectionArea
@onready var weapon_collision: Area3D = $WeaponCollision
@onready var raycast: RayCast3D = $RayCast3D

var gravity = Project.get_setting("physics/3d/default_gravity")
var is_rolling = false
var is_aiming = false
var is_blocking = false
var is_sprinting = false
var is_attacking = false

# Система характеристик
var stats: CharacterStats
var health: CombatSystem.HealthComponent
var stamina: StaminaResource

# Система инвентаря
var inventory: PlayerInventory

# Входные данные
var move_direction := Vector2.ZERO
var look_enabled = true

func _ready():
	print("Player loaded")
	initialize_stats()
	initialize_combat_components()
	initialize_inventory()
	setup_connections()
	
func initialize_stats():
	stats = CharacterStats.new()
	stats.melee_attack = 10
	stats.magic_attack = 5
	stats.defense = 5
	stats.poise = 20

func initialize_combat_components():
	health = CombatSystem.HealthComponent.new(100, 100, 20)
	stamina = StaminaResource.new(100)
	connect("health_changed", Callable(stats, "update_health"))
	connect("stamina_changed", Callable(stats, "update_stamina"))

func initialize_inventory():
	inventory = PlayerInventory.new()
	add_child(inventory)
	inventory.inventory_changed.connect(_on_inventory_changed)

func setup_connections():
	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)
	health.connect("on_death", Callable(self, "_on_player_death"))

func _process(delta):
	if !is_rolling and !is_attacking:
		handle_input()

func _physics_process(delta):
	if is_rolling:
		apply_roll_physics(delta)
		return
	
	# Применяем гравитацию
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Обработка движения
	if !is_attacking and !is_blocking:
		handle_movement(delta)
	
	move_and_slide()

func handle_input():
	# Движение
	move_direction = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	
	# Прыжок
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Спринт
	is_sprinting = Input.is_action_pressed("sprint") and move_direction.length() > 0.1 and not is_aiming
	
	# Атака
	if Input.is_action_just_pressed("attack") and stamina.current_stamina > 10 and not is_attacking:
		attack()
	
	# Блокировка
	if stamina.current_stamina > 5:
		is_blocking = Input.is_action_pressed("block") and not is_aiming
	else:
		is_blocking = false
	
	# Прицеливание
	if Input.is_action_just_pressed("aim"):
		is_aiming = !is_aiming
		look_enabled = !is_aiming

func handle_movement(delta):
	var speed = RUN_SPEED if is_sprinting else WALK_SPEED
	
	# Уменьшаем выносливость при спринте
	if is_sprinting and stamina.current_stamina > 0:
		stamina.use_stamina(SPRINT_COST * delta)
	
	# Восстанавливаем выносливость
	if not is_sprinting and not is_attacking and stamina.current_stamina < stamina.max_stamina:
		stamina.recover_stamina(delta * 15)
	
	# Рассчитываем направление движения
	var forward = -transform.basis.z
	var right = transform.basis.x
	var move_vector = (forward * move_direction.y + right * move_direction.x).normalized()
	
	# Применяем движение
	if move_vector.length() > 0.1:
		velocity.x = move_vector.x * speed
		velocity.z = move_vector.z * speed
		
		# Поворот персонажа в сторону движения при прицеливании
		if is_aiming:
			var target_rotation = atan2(move_vector.x, move_vector.z)
			rotation.y = lerp_angle(rotation.y, target_rotation, 5 * delta)
		else:
			# Поворот камеры при обычном движении
			rotate_with_camera()
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

func rotate_with_camera():
	if camera and look_enabled:
		var target_rotation = atan2(-camera.transform.basis.x.x, -camera.transform.basis.z.x)
		rotation.y = lerp_angle(rotation.y, target_rotation, 8 * get_physics_delta_time())

func rotate_to_target(target_pos: Vector3):
	var direction = (target_pos - global_position).normalized()
	var target_rotation = atan2(direction.x, direction.z)
	rotation.y = lerp_angle(rotation.y, target_rotation, 8 * get_physics_delta_time())

func attack():
	if is_attacking or is_rolling:
		return
	
	is_attacking = true
	stamina.use_stamina(15)
	
	# Анимация атаки
	if animation_player:
		animation_player.play("attack")
	
	# Проверяем столкновения с оружием через таймер
	await get_tree().create_timer(0.3).timeout  # Начало проверки после анимации
	if weapon_collision:
		var bodies = weapon_collision.get_overlapping_bodies()
		for body in bodies:
			if body.has_method("take_damage"):
				body.take_damage(stats.melee_attack)
	
	# Завершаем атаку через таймер
	await get_tree().create_timer(0.7).timeout
	is_attacking = false

func apply_roll_physics(delta):
	# Физика катка
	var roll_direction = transform.basis.x * move_direction.x + transform.basis.z * move_direction.y
	if roll_direction.length() > 0.1:
		roll_direction = roll_direction.normalized()
		velocity = roll_direction * ROLL_DISTANCE / ROLL_DURATION
	else:
		velocity = Vector3.ZERO

func _input(event):
	if event is InputEventMouseMotion and look_enabled:
		if camera:
			rotate_y(-event.relative.x * AIM_SENSITIVITY)
			camera.rotation.x = clamp(camera.rotation.x - event.relative.y * AIM_SENSITIVITY, -PI/2, PI/2)

func _on_detection_body_entered(body):
	# Обработка входа в зону обнаружения
	pass

func _on_detection_body_exited(body):
	# Обработка выхода из зоны обнаружения
	pass

func take_damage(damage: int):
	if health:
		health.take_damage(max(1, damage - stats.defense))

func heal(amount: int):
	if health:
		health.take_healing(amount)

func use_stamina(amount: float):
	if stamina:
		stamina.use_stamina(amount)

func recover_stamina(amount: float):
	if stamina:
		stamina.recover_stamina(amount)

func add_item_to_inventory(item: InventorySystem.Item, count: int = 1) -> bool:
	return inventory.add_item(item, count)

func add_items_to_inventory(items: Array) -> bool:
	for item_data in items:
		if item_data is Dictionary and item_data.has("item") and item_data.has("count"):
			inventory.add_item(item_data.item, item_data.count)
		elif item_data is InventorySystem.Item:
			inventory.add_item(item_data, 1)
	return true

func use_item(item_id: String) -> bool:
	return inventory.use_item(item_id)

func equip_item(item: InventorySystem.Item, slot: String) -> bool:
	return inventory.equip_item(item, slot)

func _on_inventory_changed():
	# Обновляем характеристики при изменении экипировки
	update_stats_from_equipment()

func update_stats_from_equipment():
	# Применяем бонусы от экипировки к характеристикам
	var equipment_stats = inventory.get_equipment_stats()
	stats.modify_melee_attack(equipment_stats.melee_attack)
	stats.modify_defense(equipment_stats.defense)

func _on_player_death():
	emit_signal("player_died")
	queue_free()

# Методы для получения значений (для системы сохранения)
func get_health():
	if health:
		return health.current_health
	return null

func get_max_health():
	if health:
		return health.max_health
	return null

func get_stamina():
	if stamina:
		return stamina.current_stamina
	return null

func get_max_stamina():
	if stamina:
		return stamina.max_stamina
	return null

# Класс для управления выносливостью
class StaminaResource:
	signal stamina_changed(current_value, max_value)
	
	var current_stamina: float
	var max_stamina: float
	
	func _init(initial_stamina: float = 100):
		max_stamina = initial_stamina
		current_stamina = max_stamina
	
	func use_stamina(amount: float):
		current_stamina = max(0, current_stamina - amount)
		stamina_changed.emit(current_stamina, max_stamina)
	
	func recover_stamina(amount: float):
		current_stamina = min(max_stamina, current_stamina + amount)
		stamina_changed.emit(current_stamina, max_stamina)