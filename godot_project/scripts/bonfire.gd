class_name Bonfire extends Interactable

signal checkpoint_activated(bonfire)

var is_activated: bool = false
var respawn_position: Vector3
var activation_effect: Node3D
var fire_particles: GPUParticles3D

func _ready():
	interaction_text = "Rest at Bonfire (E)"
	respawn_position = global_position + Vector3(0, 1, 0)  # Позиция возрождения перед костром
	
	# Создаем огонь костра
	create_fire_visual()

func create_fire_visual():
	# Создаем частицы огня
	fire_particles = GPUParticles3D.new()
	fire_particles.emitting = true
	fire_particles.amount = 50
	fire_particles.lifetime = 2.0
	
	var material = ParticleProcessMaterial.new()
	material.velocity_min = Vector3(-1, 5, -1)
	material.velocity_max = Vector3(1, 10, 1)
	material.gravity = Vector3(0, -2, 0)
	material.scale_min = 0.1
	material.scale_max = 0.3
	fire_particles.process_material = material
	
	# Добавляем текстуру огня (если доступна)
	if ResourceLoader.exists("res://assets/textures/fire.png"):
		var albedo_texture = load("res://assets/textures/fire.png")
		var material = StandardMaterial3D.new()
		material.albedo_texture = albedo_texture
		fire_particles.set_material_override(material)
	
	add_child(fire_particles)
	fire_particles.owner = self
	fire_particles.position = Vector3(0, 1.5, 0)

func _on_interact(user):
	if not is_activated:
		activate_checkpoint(user)

func activate_checkpoint(user):
	if user is Player:
		is_activated = true
		respawn_position = user.global_position
		interaction_text = "Rest at Bonfire (E) - Activated"
		
		emit_signal("checkpoint_activated", self)
		
		# Лечение игрока при активации костра
		if user.combat_entity:
			user.combat_entity.take_healing(int(user.combat_entity.health.max_health * 0.5))
		
		print("Bonfire activated! Position saved.")

func rest_at_bonfire(user):
	if user is Player:
		# Возрождение на точке костра
		user.global_position = respawn_position
		if user.combat_entity:
			user.combat_entity.take_healing(user.combat_entity.health.max_health)  # Полное лечение
		print("Player rested at bonfire and was healed.")

func get_respawn_position() -> Vector3:
	return respawn_position

func heal_area_players(range: float = 10.0):
	# Находит всех игроков в радиусе действия и лечит их
	var players_in_range = get_players_in_range(range)
	for player in players_in_range:
		if player.combat_entity:
			player.combat_entity.take_healing(int(player.combat_entity.health.max_health * 0.1))  # Малое лечение

func get_players_in_range(range: float) -> Array:
	# Возвращает список игроков в радиусе действия
	var players = []
	var bodies = get_overlapping_bodies()
	for body in bodies:
		if body is Player:
			if global_position.distance_to(body.global_position) <= range:
				players.append(body)
	return players