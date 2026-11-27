@icon("uid://bwokdjuvao5hf")
extends Skill

func _on_aquired_by_actor():
	for skill : Skill in actor_parent.get_children():
		if skill.has_node("Potion"):
			var potion : Potion = skill.get_node("Potion")
			potion.futile_stacks += 1
	actor_parent.learned_skill.connect(_on_actor_aquired_skill)

func _on_actor_aquired_skill(skill : Skill):
	if skill.has_node("Potion"):
		var potion : Potion = skill.get_node("Potion")
		potion.futile_stacks += 1
