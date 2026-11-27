@icon("uid://doabi4lgafr4a")
extends Skill


func _actor_description(_actor : Actor) -> String:
	return Write.attr_reducing_potion_desc("con", 6, %Potion.current_mode, %Potion.enhanced) + "[p]Hp will be reduced by the amount of max hp lost.[/p]"
