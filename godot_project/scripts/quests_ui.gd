class_name QuestsUI extends Control

@onready var quests_list: ItemList = %QuestsList
@onready var details_label: Label = %DetailsLabel
@onready var close_button: Button = %CloseButton

var quest_system: QuestSystem

func _ready():
	close_button.pressed.connect(hide)
	quests_list.item_selected.connect(_on_quest_selected)
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed():
	if visible:
		update_quests_display()

func set_quest_system(qs: QuestSystem):
	quest_system = qs
	update_quests_display()

func update_quests_display():
	quests_list.clear()
	
	if quest_system != null:
		var active_quests = quest_system.get_active_quests()
		for quest in active_quests:
			var status_text = ""
			match quest.status:
				QuestSystem.QuestStatus.IN_PROGRESS:
					status_text = " [IN PROGRESS]"
				QuestSystem.QuestStatus.COMPLETED:
					status_text = " [COMPLETED]"
			
			quests_list.add_item(quest.title + status_text)
			quests_list.set_item_metadata(quests_list.get_item_count() - 1, quest)

func _on_quest_selected(index):
	if quest_system != null:
		var selected_quest = quests_list.get_item_metadata(index) as QuestSystem.Quest
		if selected_quest:
			var details_text = "Title: " + selected_quest.title + "\n"
			details_text += "Description: " + selected_quest.description + "\n"
			details_text += "Status: "
			
			match selected_quest.status:
				QuestSystem.QuestStatus.NOT_STARTED:
					details_text += "Not Started"
				QuestSystem.QuestStatus.IN_PROGRESS:
					details_text += "In Progress"
				QuestSystem.QuestStatus.COMPLETED:
					details_text += "Completed"
				QuestSystem.QuestStatus.FAILED:
					details_text += "Failed"
			
			details_text += "\nObjectives:\n"
			for objective in selected_quest.objectives:
				var completed_text = "✓" if objective.is_completed else "○"
				details_text += completed_text + " " + objective.description
				if objective.target_amount > 1:
					details_text += " (" + str(objective.current_amount) + "/" + str(objective.target_amount) + ")"
				details_text += "\n"
			
			details_label.text = details_text

func toggle_visibility():
	if visible:
		hide()
	else:
		show()
		update_quests_display()