@icon("uid://dx4hef0jchcek")
extends Skill

func _actor_description(_actor : Actor) -> String:
	match %Potion.current_mode:
		Potion.modes.DRINK:
			return "[p]" + _actor.character_name + " gains 4 warding for 5 turns[/p]"
		Potion.modes.IMBUE:
			return "[p]The next 3 weapon attacks apply 4 warding for 5 turns[/p]"
		Potion.modes.DRINK:
			return"[p]Target gains 4 warding for 5 turns.[/p]"
	return description
