extends Skill

func _actor_description(_actor : Actor) -> String:
	match %Potion.current_mode:
		Potion.modes.DRINK:
			return "[p]" + _actor.character_name + " removes all thier status effects.[/p]"
		Potion.modes.IMBUE:
			return "[p]The next 3 weapon attacks remove all of the target's status effects[/p]"
		Potion.modes.THROW:
			return"[p]remove all of the target's status effects[/p]"
	return description


func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	combat_object_grandparent.wipe_status_effects()
	%Action.finish()
