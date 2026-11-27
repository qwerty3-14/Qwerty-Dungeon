@icon("uid://b6jlsmrkn3vur")
extends Skill

const STATUS_EFFECT = preload("uid://l2igo7vnudx")

func _actor_description(_actor : Actor) -> String:
	var damage = Damage.new(_actor.potency.value, Damage.Type.POISON, %Action, actor_parent)
	match %Potion.current_mode:
		Potion.modes.DRINK:
			return"[p]" + _actor.character_name + " takes " + str(damage) + "[p]" + _actor.character_name + " recives " + str(damage) + " at the end of the next 5 phases[/p]"
		Potion.modes.IMBUE:
			return "[p]The next 3 weapon attacks gain " + str(damage) +" and inflict poison causing " + str(damage) + " at the end of the next 5 phases[/p]"
		Potion.modes.THROW:
			return"[p]Target takes " + str(damage) + "[p]Target recives " + str(damage) + " at the end of the next 5 phases[/p]"
	return description

func _on_action_tile_position_clicked(_tile_pos: Vector2i) -> void:
	var damage : Damage = Damage.new(actor_parent.potency.value, Damage.Type.POISON, %Action, actor_parent)
	combat_object_grandparent.receive_damage(damage)
	var status := STATUS_EFFECT.instantiate()
	status.damage = damage
	combat_object_grandparent.apply_status_effect(status)
	%Action.finish()
