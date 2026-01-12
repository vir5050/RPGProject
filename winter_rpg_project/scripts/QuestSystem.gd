class_name Quest
extends Resource

# A basic quest structure
var quest_id: String
var title: String
var description: String
var objectives: Array[QuestObjective]
var reward_experience: int
var reward_items: Array[Inventory.ItemData]
var is_complete: bool = false
var is_active: bool = false

func _init(id: String, quest_title: String, quest_description: String):
	quest_id = id
	title = quest_title
	description = quest_description
	objectives = []
	reward_experience = 0
	reward_items = []


class QuestObjective:
	var objective_type: String  # "collect", "defeat", "explore", etc.
	var target: String
	var current_count: int = 0
	var required_count: int = 1
	var description: String
	var is_complete: bool = false
	
	func _init(type: String, desc: String, target_str: String = "", required: int = 1):
		objective_type = type
		description = desc
		target = target_str
		required_count = required


class QuestSystem:
	extends Node
	
	var active_quests: Array[Quest] = []
	var completed_quests: Array[Quest] = []
	signal quest_updated(quest: Quest)
	signal quest_completed(quest: Quest)
	
	# Add a new quest
	func add_quest(quest: Quest) -> bool:
		if !is_quest_active(quest.quest_id):
			quest.is_active = true
			active_quests.append(quest)
			quest_updated.emit(quest)
			return true
		return false
	
	# Complete an objective of a quest
	func complete_objective(quest_id: String, objective_idx: int) -> bool:
		var quest = get_active_quest(quest_id)
		if quest:
			if objective_idx < quest.objectives.size():
				var objective = quest.objectives[objective_idx]
				objective.current_count += 1
				
				if objective.current_count >= objective.required_count:
					objective.is_complete = true
					
				# Check if all objectives are complete
				var all_complete = true
				for obj in quest.objectives:
					if !obj.is_complete:
						all_complete = false
						break
				
				if all_complete:
					complete_quest(quest)
				
				quest_updated.emit(quest)
				return true
		return false
	
	# Complete a quest
	func complete_quest(quest: Quest) -> void:
		if active_quests.has(quest):
			quest.is_complete = true
			active_quests.erase(quest)
			completed_quests.append(quest)
			
			# Give rewards
			give_rewards(quest)
			
			quest_completed.emit(quest)
	
	# Get an active quest by ID
	func get_active_quest(quest_id: String) -> Quest:
		for quest in active_quests:
			if quest.quest_id == quest_id:
				return quest
		return null
	
	# Check if a quest is active
	func is_quest_active(quest_id: String) -> bool:
		return get_active_quest(quest_id) != null
	
	# Check if a quest is completed
	func is_quest_completed(quest_id: String) -> bool:
		for quest in completed_quests:
			if quest.quest_id == quest_id:
				return true
		return false
	
	# Give rewards for completing a quest
	func give_rewards(quest: Quest) -> void:
		# This would typically connect to the player's inventory and stats
		print("Quest completed! Rewards given: ", quest.reward_experience, " XP")
	
	# Progress a quest objective by type
	func progress_objective_by_type(quest_id: String, objective_type: String, progress_amount: int = 1) -> bool:
		var quest = get_active_quest(quest_id)
		if quest:
			for i in range(quest.objectives.size()):
				var objective = quest.objectives[i]
				if objective.objective_type == objective_type:
					for j in range(progress_amount):
						complete_objective(quest_id, i)
					return true
		return false