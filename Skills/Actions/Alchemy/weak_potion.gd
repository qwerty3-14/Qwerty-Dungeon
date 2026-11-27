@icon("uid://c2ds04tpypeac")
extends Skill


func _actor_description(_actor : Actor) -> String:
	return Write.attr_reducing_potion_desc("mgt", 4, %Potion.current_mode, %Potion.enhanced)
