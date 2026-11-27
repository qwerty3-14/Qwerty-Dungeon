@icon("uid://5hprfhaj1i8v")
extends Skill

func _on_aquired_by_actor():
	combat_object_grandparent.modifying_damage_recieved.connect(_on_modifying_damage_received)

func _on_modifying_damage_received(damage : Damage):
	if damage.type == Damage.Type.FIRE:
		combat_object_grandparent.modifying_damage_receieved_multiplier_SR *= 0
