@icon("uid://bppilb0o4mksd")
extends Skill

func _on_aquired_by_actor():
	combat_object_grandparent.warding.add_base(1)

func _removed():
	combat_object_grandparent.warding.add_base(-1)
