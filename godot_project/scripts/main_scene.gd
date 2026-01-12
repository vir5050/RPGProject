class_name MainScene extends Node

@onready var player = $Player
@onready var game_manager = $GameManager

func _ready():
	print("Main scene loaded")
	
func _process(delta):
	pass