class_name CombatSystem extends Resource

# Сигналы для боевой системы
signal entity_damaged(entity, damage_dealt, damage_type)
signal entity_healed(entity, healing_amount)
signal entity_killed(entity)

# Перечисление типов урона
enum DamageType { PHYSICAL, MAGIC, POISON, FIRE, ICE }

# Класс для представления атаки
class Attack:
	var name: String
	var base_damage: int
	var damage_type: DamageType
	var attack_speed: float
	var range: float
	var knockback_power: float
	var stagger_value: float
	
	func _init(p_name: String, p_base_damage: int, p_damage_type: DamageType, p_attack_speed: float, p_range: float, p_knockback_power: float = 0.0, p_stagger_value: float = 0.0):
		name = p_name
		base_damage = p_base_damage
		damage_type = p_damage_type
		attack_speed = p_attack_speed
		range = p_range
		knockback_power = p_knockback_power
		stagger_value = p_stagger_value

# Компонент здоровья
class HealthComponent:
	signal health_changed(current_value, max_value)
	signal death_occurred
	
	var current_health: int
	var max_health: int
	var is_alive: bool = true
	var stagger: float = 0.0
	var max_stagger: float = 100.0
	var poise: float = 20.0  # Сопротивление оглушению
	
	func _init(p_max_health: int, p_max_stagger: float = 100.0, p_poise: float = 20.0):
		max_health = p_max_health
		current_health = max_health
		max_stagger = p_max_stagger
		poise = p_poise
	
	func take_damage(damage: int, damage_type: DamageType = DamageType.PHYSICAL, stagger_value: float = 0.0):
		current_health = max(0, current_health - damage)
		
		# Рассчитываем оглушение с учетом поузера
		var effective_stagger = max(0, stagger_value - poise * 0.5)
		stagger = min(max_stagger, stagger + effective_stagger)
		
		health_changed.emit(current_health, max_health)
		
		entity_damaged.emit(self, damage, damage_type)
		
		if current_health <= 0:
			die()
	
	func take_healing(healing: int):
		var old_health = current_health
		current_health = min(max_health, current_health + healing)
		var actual_healing = current_health - old_health
		health_changed.emit(current_health, max_health)
		entity_healed.emit(self, actual_healing)
	
	func die():
		is_alive = false
		entity_killed.emit(self)
		death_occurred.emit()
	
	func reset_stagger():
		stagger = 0.0
	
	func is_staggered() -> bool:
		return stagger >= max_stagger

# Компонент выносливости
class StaminaComponent:
	signal stamina_changed(current_value, max_value)
	
	var current_stamina: float
	var max_stamina: float
	var recovery_rate: float = 15.0
	
	func _init(p_max_stamina: float = 100.0, p_recovery_rate: float = 15.0):
		max_stamina = p_max_stamina
		current_stamina = max_stamina
		recovery_rate = p_recovery_rate
	
	func consume_stamina(amount: float):
		current_stamina = max(0, current_stamina - amount)
		stamina_changed.emit(current_stamina, max_stamina)
	
	func restore_stamina(amount: float):
		current_stamina = min(max_stamina, current_stamina + amount)
		stamina_changed.emit(current_stamina, max_stamina)
	
	func restore_stamina_over_time(delta: float):
		if current_stamina < max_stamina:
			current_stamina = min(max_stamina, current_stamina + recovery_rate * delta)
			stamina_changed.emit(current_stamina, max_stamina)

# Базовый класс для боевого взаимодействия
class CombatEntity:
	var health: HealthComponent
	var stamina: StaminaComponent
	var attacks: Array[Attack]
	var defense: int
	var magic_resistance: int
	var poise: float
	
	func _init(p_max_health: int, p_max_stamina: float = 100.0, p_defense: int = 0, p_magic_resistance: int = 0, p_poise: float = 20.0):
		health = HealthComponent.new(p_max_health, p_poise * 5, p_poise)
		stamina = StaminaComponent.new(p_max_stamina)
		attacks = []
		defense = p_defense
		magic_resistance = p_magic_resistance
		poise = p_poise
	
	# Метод для выполнения атаки
	func perform_attack(target: CombatEntity, attack: Attack) -> bool:
		if not health.is_alive or not target.health.is_alive:
			return false
		
		# Рассчитываем урон с учетом защиты
		var damage = calculate_damage(attack, target)
		var stagger_value = attack.stagger_value
		
		target.take_damage(damage, attack.damage_type, stagger_value)
		
		# Потребляем выносливость при атаке
		if stamina:
			stamina.consume_stamina(10 + attack.base_damage * 0.2)
		
		return true
	
	# Расчет урона с учетом всех модификаторов
	func calculate_damage(attack: Attack, target: CombatEntity) -> int:
		var base_damage = attack.base_damage
		
		# Модификация урона в зависимости от типа
		var final_damage = 0
		match attack.damage_type:
			DamageType.PHYSICAL:
				final_damage = max(1, base_damage - target.defense)
			DamageType.MAGIC:
				final_damage = max(1, base_damage - target.magic_resistance)
			_:
				final_damage = base_damage
		
		return int(final_damage)
	
	# Метод для получения урона
	func take_damage(damage: int, damage_type: DamageType = DamageType.PHYSICAL, stagger_value: float = 0.0):
		health.take_damage(damage, damage_type, stagger_value)
	
	# Метод для лечения
	func take_healing(healing: int):
		health.take_healing(healing)
	
	# Добавление атаки
	func add_attack(attack: Attack):
		attacks.append(attack)
	
	# Удаление атаки
	func remove_attack(attack_name: String):
		for i in range(attacks.size()):
			if attacks[i].name == attack_name:
				attacks.remove_at(i)
				break