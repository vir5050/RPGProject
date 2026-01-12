class_name CharacterStats extends Resource

# Сигналы для отслеживания изменений
signal health_changed(current_value, max_value)
signal stamina_changed(current_value, max_value)
signal stats_changed

# Базовые характеристики
var melee_attack: int = 10
var magic_attack: int = 5
var defense: int = 5
var poise: int = 20
var max_health: int = 100
var max_stamina: int = 100

# Текущие значения
var current_health: int
var current_stamina: int

func _init():
	current_health = max_health
	current_stamina = max_stamina

# Методы для обновления значений
func update_health(current_val, max_val):
	current_health = current_val if current_val != null else current_health
	max_health = max_val if max_val != null else max_health
	health_changed.emit(current_health, max_health)

func update_stamina(current_val, max_val):
	current_stamina = current_val if current_val != null else current_stamina
	max_stamina = max_val if max_val != null else max_stamina
	stamina_changed.emit(current_stamina, max_stamina)

# Методы для изменения характеристик
func modify_melee_attack(amount: int):
	melee_attack += amount
	stats_changed.emit()

func modify_magic_attack(amount: int):
	magic_attack += amount
	stats_changed.emit()

func modify_defense(amount: int):
	defense += amount
	stats_changed.emit()

func modify_poise(amount: int):
	poise += amount
	stats_changed.emit()

# Метод для полного обновления характеристик
func set_stat(stat_name: String, value: int):
	match stat_name:
		"melee_attack":
			melee_attack = value
		"magic_attack":
			magic_attack = value
		"defense":
			defense = value
		"poise":
			poise = value
	stats_changed.emit()

# Получение значения характеристики
func get_stat(stat_name: String) -> int:
	match stat_name:
		"melee_attack":
			return melee_attack
		"magic_attack":
			return magic_attack
		"defense":
			return defense
		"poise":
			return poise
		"max_health":
			return max_health
		"max_stamina":
			return max_stamina
		"current_health":
			return current_health
		"current_stamina":
			return current_stamina
	return 0

# Метод для сериализации (для системы сохранения)
func serialize() -> Dictionary:
	return {
		"melee_attack": melee_attack,
		"magic_attack": magic_attack,
		"defense": defense,
		"poise": poise,
		"max_health": max_health,
		"max_stamina": max_stamina,
		"current_health": current_health,
		"current_stamina": current_stamina
	}

# Метод для десериализации (для системы загрузки)
func deserialize(data: Dictionary):
	if data.has("melee_attack"):
		melee_attack = data.melee_attack
	if data.has("magic_attack"):
		magic_attack = data.magic_attack
	if data.has("defense"):
		defense = data.defense
	if data.has("poise"):
		poise = data.poise
	if data.has("max_health"):
		max_health = data.max_health
	if data.has("max_stamina"):
		max_stamina = data.max_stamina
	if data.has("current_health"):
		current_health = data.current_health
	if data.has("current_stamina"):
		current_stamina = data.current_stamina
	
	health_changed.emit(current_health, max_health)
	stamina_changed.emit(current_stamina, max_stamina)
	stats_changed.emit()