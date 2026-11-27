@icon("uid://cctgu51pb1g0j")
extends Skill

const POTION_NAME := ["Misfortune Potion", "Sloth Potion", "Spellbane Potion", "Stupid Potion", "Thinning Potion", "Weak Potion"]

func _on_aquired_by_actor():
	for skill : Skill in actor_parent.get_children():
		if POTION_NAME.has(skill.display_name):
			skill.get_node("Potion").enhanced = true
	actor_parent.learned_skill.connect(_on_actor_aquired_skill)

func _on_actor_aquired_skill(skill : Skill):
	if POTION_NAME.has(skill.display_name):
		skill.get_node("Potion").enhanced = true
