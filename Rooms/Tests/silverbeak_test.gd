extends Room


func _on_ready() -> void:
	SkillLibrary.give_skill_to_actor(%Scarlet.get_node("Actor"), "Primordia")
	SkillLibrary.give_skill_to_actor(%Scarlet.get_node("Actor"), "Miasma")
	SkillLibrary.give_skill_to_actor(%Scarlet.get_node("Actor"), "Potent Miasma")
	SkillLibrary.give_skill_to_actor(%Scarlet.get_node("Actor"), "Weakening Miasma")
	SkillLibrary.give_skill_to_actor(%Scarlet.get_node("Actor"), "Expansion")
