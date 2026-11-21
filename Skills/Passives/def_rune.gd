extends Skill

func _on_aquired_by_actor():
	combat_object_grandparent.defense.add_base(1)

func _removed():
	combat_object_grandparent.defense.add_base(-1)
