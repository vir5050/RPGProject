extends CharacterBody2D

# Winter NPC variables
@export var npc_name: String = "Villager"
@export var dialogue: Array[String] = ["Hello, traveler!", "Be careful in the cold!"]
@export var has_quest: bool = false
@export var quest_data: Quest

var player_detection_area: Area2D
var is_player_nearby: bool = false
var quest_system: QuestSystem

func _ready():
	# Setup detection area
	player_detection_area = Area2D.new()
	player_detection_area.name = "PlayerDetectionArea"
	var collision_shape = CollisionShape2D.new()
	collision_shape.shape = CircleShape2D.new()
	collision_shape.shape.radius = 50
	player_detection_area.add_child(collision_shape)
	add_child(player_detection_area)
	
	player_detection_area.body_entered.connect(_on_player_entered_area)
	player_detection_area.body_exited.connect(_on_player_exited_area)
	
	# Create a sample quest if this NPC gives quests
	if has_quest:
		quest_data = Quest.new("collect_firewood", "Firewood Collection", "Collect firewood to help keep the village warm during winter.")
		
		# Add objectives to the quest
		var collect_objective = Quest.QuestObjective.new("collect", "Collect 5 pieces of firewood", "firewood", 5)
		quest_data.objectives.append(collect_objective)
		quest_data.reward_experience = 100

func _on_player_entered_area(body):
	if body.has_method("gain_experience"):  # Assuming it's the player
		is_player_nearby = true
		print(npc_name + " says: Press E to interact.")
		
		# If NPC has a quest and player doesn't already have it, offer the quest
		if has_quest and quest_system:
			if !quest_system.is_quest_active(quest_data.quest_id) and !quest_system.is_quest_completed(quest_data.quest_id):
				offer_quest(body)

func _on_player_exited_area(body):
	is_player_nearby = false

func offer_quest(player):
	if quest_system:
		quest_system.add_quest(quest_data)
		print(npc_name + " offered you a quest: " + quest_data.title)

func _input(event):
	if event.is_action_pressed("ui_accept") and is_player_nearby:  # E key to interact
		show_dialogue()

func show_dialogue():
	if dialogue.size() > 0:
		var random_line = dialogue[randi() % dialogue.size()]
		print(npc_name + ": " + random_line)

# Function to set the quest system reference
func set_quest_system(qs: QuestSystem):
	quest_system = qs