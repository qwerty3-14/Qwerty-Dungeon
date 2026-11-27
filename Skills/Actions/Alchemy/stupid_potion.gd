@icon("uid://hcymu0i3kcyy")
extends Skill


func _actor_description(_actor : Actor) -> String:
	return Write.attr_reducing_potion_desc("int", 8, %Potion.current_mode, %Potion.enhanced)
