class_name CombatSystem extends Resource

# Класс для представления атаки
class Attack:
	var name: String
	var damage: int
	var attack_speed: float
	var range: float
	
	func _init(p_name: String, p_damage: int, p_attack_speed: float, p_range: float):
		name = p_name
		damage = p_damage
		attack_speed = p_attack_speed
		range = p_range

# Компонент здоровья
class HealthComponent:
	var current_health: int
	var max_health: int
	var is_alive: bool = true
	
	func _init(p_max_health: int):
		max_health = p_max_health
		current_health = max_health
	
	func take_damage(damage: int):
		current_health = max(0, current_health - damage)
		if current_health <= 0:
			is_alive = false
			on_death()
	
	func heal(amount: int):
		current_health = min(max_health, current_health + amount)
	
	func on_death():
		# Вызывается при смерти объекта
		print("Object died!")

# Базовый класс для боевого взаимодействия
class CombatEntity:
	var health: HealthComponent
	var attacks: Array[Attack]
	var defense: int
	
	func _init(p_max_health: int, p_defense: int = 0):
		health = HealthComponent.new(p_max_health)
		attacks = []
		defense = p_defense
	
	# Метод для выполнения атаки
	func perform_attack(target: CombatEntity, attack: Attack) -> bool:
		if target.health.is_alive:
			# Рассчитываем урон с учетом защиты
			var damage = max(1, attack.damage - target.defense)
			target.health.take_damage(damage)
			print("Attack: ", attack.name, " dealt ", damage, " damage to target.")
			return true
		return false
	
	# Метод для получения урона без атаки
	func take_damage(damage: int):
		health.take_damage(damage)
	
	# Добавление атаки
	func add_attack(attack: Attack):
		attacks.append(attack)
	
	# Удаление атаки
	func remove_attack(attack_name: String):
		for i in range(attacks.size()):
			if attacks[i].name == attack_name:
				attacks.remove_at(i)
				break