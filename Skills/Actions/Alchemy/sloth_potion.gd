@icon("uid://chx1op1vwertn")
extends Skill


func _actor_description(_actor : Actor) -> String:
	return Write.attr_reducing_potion_desc("spd", 6, %Potion.current_mode, %Potion.enhanced)
