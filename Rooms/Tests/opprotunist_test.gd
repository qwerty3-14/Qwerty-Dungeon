extends Room



func _on_ready() -> void:
	SkillLibrary.give_skill_to_actor(%Narine.get_node("Actor"), "Opportunist")
	SkillLibrary.give_skill_to_actor(%Scarlet.get_node("Actor"), "Necromancy")
