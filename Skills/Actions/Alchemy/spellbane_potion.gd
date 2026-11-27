@icon("uid://b0f7ofkxfvrl4")
extends Skill


func _actor_description(_actor : Actor) -> String:
	return Write.attr_reducing_potion_desc("pot", 4, %Potion.current_mode, %Potion.enhanced)
