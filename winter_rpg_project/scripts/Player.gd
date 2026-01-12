extends CharacterBody2D

# Player movement variables
@export var speed := 200.0
var velocity := Vector2.ZERO

# Animation variables
var animated_sprite: AnimatedSprite2D

# RPG variables
var inventory: Inventory
var health: int = 100
var max_health: int = 100
var level: int = 1
var experience: int = 0
var experience_for_next_level: int = 100

func _ready():
	animated_sprite = $AnimatedSprite2D
	inventory = Inventory.new()
	
	# Add some starting items to the inventory
	var starting_item = Inventory.ItemData.new("winter_coat", "Winter Coat", "A warm coat for cold weather", null)
	inventory.add_item(starting_item)

# Function to take damage
func take_damage(amount: int):
	health -= amount
	if health <= 0:
		health = 0
		die()

# Function to heal
func heal(amount: int):
	health += amount
	if health > max_health:
		health = max_health

# Function to gain experience
func gain_experience(amount: int):
	experience += amount
	if experience >= experience_for_next_level:
		level_up()

# Level up function
func level_up():
	level += 1
	experience -= experience_for_next_level
	experience_for_next_level = int(experience_for_next_level * 1.5)
	max_health += 20
	health = max_health

# Die function
func die():
	print("Player died!")
	# In a real game, you would implement game over logic here

# Function to set the quest system
func set_quest_system(qs: QuestSystem):
	# Not implemented in basic version, but available for future expansion
	pass

func _physics_process(delta):
	# Calculate movement direction
	var input_vector = Vector2.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	
	# Normalize diagonal movement
	if input_vector.length() > 0:
		input_vector = input_vector.normalized()
	
	# Apply movement
	velocity = input_vector * speed
	move_and_slide()
	
	# Handle animation
	if velocity.length() > 0:
		animated_sprite.play("walk")
		if abs(velocity.x) > abs(velocity.y):
			if velocity.x > 0:
				animated_sprite.flip_h = false
			else:
				animated_sprite.flip_h = true
		else:
			if velocity.y < 0:
				animated_sprite.play("walk_up")
	else:
		animated_sprite.stop()
		animated_sprite.frame = 0

# Handle input actions
func _input(event):
	pass