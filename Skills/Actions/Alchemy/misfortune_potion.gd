@icon("uid://cslbkjvomil08")
extends Skill

func _actor_description(_actor : Actor) -> String:
	return Write.attr_reducing_potion_desc("lck", 8, %Potion.current_mode, %Potion.enhanced)
