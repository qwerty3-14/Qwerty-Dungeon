@icon("uid://dvgbxgceum313")
extends Skill

func _on_aquired_by_actor():
	actor_parent.learned_skill.connect(_on_actor_aquired_skill)
	for skill : Skill in actor_parent.get_children():
		if skill.display_name == "Miasma":
			skill.radius += 0.8

func _on_actor_aquired_skill(_skill : Skill):
	if _skill.display_name == "Miasma":
		_skill.radius += 0.8
