class_name Enemy extends CharacterBody3D

signal enemy_died(enemy)
signal health_changed(current_value, max_value)

# Состояния врага
enum State { PATROL, CHASE, ATTACK, STUNNED, DEAD }

# Основные параметры врага
var state: State = State.PATROL
var combat_entity: CombatSystem.CombatEntity
var stats: CharacterStats

# Параметры поведения
var patrol_points: Array[Vector3] = []
var current_patrol_index: int = 0
var move_speed: float = 3.0
var chase_distance: float = 15.0
var attack_distance: float = 2.5
var detection_range: float = 20.0
var rotation_speed: float = 3.0

# Ссылки на узлы
@onready var player_detector: Area3D = $PlayerDetector
@onready var attack_detector: Area3D = $AttackDetector
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var ai_timer: Timer = $AITimer

# Цель
var target_player: Player = null

func _ready():
	initialize_enemy()
	setup_connections()
	start_ai_behavior()

func initialize_enemy():
	# Создаем боевую систему для врага
	combat_entity = CombatSystem.CombatEntity.new(100, 100, 5, 2, 15)
	
	# Подключаем сигналы
	combat_entity.health.health_changed.connect(_on_health_changed)
	combat_entity.health.death_occurred.connect(_on_death)
	
	# Создаем статистику врага
	stats = CharacterStats.new()
	stats.melee_attack = 15
	stats.magic_attack = 0
	stats.defense = 5
	stats.poise = 15
	stats.max_health = 100
	stats.current_health = 100

func setup_connections():
	player_detector.body_entered.connect(_on_player_detected)
	player_detector.body_exited.connect(_on_player_lost)
	attack_detector.body_entered.connect(_on_attack_target_entered)
	attack_detector.body_exited.connect(_on_attack_target_exited)

func start_ai_behavior():
	ai_timer.timeout.connect(_update_ai)
	ai_timer.wait_time = 0.5
	ai_timer.start()

func _physics_process(delta):
	match state:
		State.PATROL:
			patrol(delta)
		State.CHASE:
			chase(delta)
		State.ATTACK:
			attack(delta)
		State.STUNNED:
			# Враг оглушен, ждем
			pass
		State.DEAD:
			# Враг мертв, ничего не делаем
			pass

func _update_ai():
	if state == State.PATROL:
		# Проверяем, видим ли мы игрока
		if target_player:
			var distance = global_position.distance_to(target_player.global_position)
			if distance <= chase_distance:
				state = State.CHASE
	elif state == State.CHASE:
		# Проверяем, пора ли атаковать
		if target_player:
			var distance = global_position.distance_to(target_player.global_position)
			if distance <= attack_distance:
				state = State.ATTACK
			elif distance > chase_distance:
				state = State.PATROL
	elif state == State.ATTACK:
		# Проверяем, вышел ли игрок из зоны атаки
		if target_player:
			var distance = global_position.distance_to(target_player.global_position)
			if distance > attack_distance:
				state = State.CHASE
		else:
			state = State.PATROL

func patrol(delta):
	if patrol_points.size() > 0:
		var target_point = patrol_points[current_patrol_index]
		var direction = (target_point - global_position).normalized()
		
		velocity = direction * move_speed
		move_and_slide()
		
		# Поворачиваемся в сторону движения
		if velocity.length() > 0.1:
			var target_rotation = atan2(velocity.x, velocity.z)
			rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)
		
		# Проверяем, достигли ли точки
		if global_position.distance_to(target_point) < 1.0:
			current_patrol_index = (current_patrol_index + 1) % patrol_points.size()

func chase(delta):
	if target_player:
		var direction = (target_player.global_position - global_position).normalized()
		
		velocity = direction * move_speed * 1.2  # Враг бегает быстрее
		move_and_slide()
		
		# Поворачиваемся к игроку
		var target_rotation = atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)

func attack(delta):
	# Атака реализуется через анимацию и сигналы
	if target_player and animation_player and !animation_player.is_playing():
		animation_player.play("attack")

func take_damage(damage: int, damage_type: CombatSystem.DamageType = CombatSystem.DamageType.PHYSICAL, stagger_value: float = 0.0):
	combat_entity.take_damage(damage, damage_type, stagger_value)
	
	# Переходим в состояние преследования при получении урона
	if state != State.DEAD:
		state = State.CHASE

func _on_player_detected(player):
	if player is Player:
		target_player = player
		if state == State.PATROL:
			state = State.CHASE

func _on_player_lost(player):
	if player == target_player:
		target_player = null
		if state == State.CHASE or state == State.ATTACK:
			state = State.PATROL

func _on_attack_target_entered(body):
	# Начинаем атаку, если это игрок
	if body is Player and state != State.DEAD:
		state = State.ATTACK

func _on_attack_target_exited(body):
	# Заканчиваем атаку, если игрок вышел из зоны атаки
	if body is Player and state == State.ATTACK:
		state = State.CHASE

func _on_health_changed(current, max):
	emit_signal("health_changed", current, max)
	
	# Обновляем статистику
	stats.current_health = current
	stats.max_health = max

func _on_death():
	state = State.DEAD
	emit_signal("enemy_died", self)
	
	# Останавливаем все действия
	velocity = Vector3.ZERO
	
	# Воспроизводим анимацию смерти
	if animation_player:
		animation_player.play("death")
	
	# Удаляем врага через некоторое время
	await get_tree().create_timer(3.0).timeout
	queue_free()

func get_health():
	return combat_entity.health.current_health

func get_max_health():
	return combat_entity.health.max_health