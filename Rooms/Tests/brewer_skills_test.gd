extends Room


func _on_ready() -> void:
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Spellbane Potion")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Weak Potion")
	SkillLibrary.give_skill_to_actor.call_deferred(%Sydney.get_node("Actor"), "Throw Potion")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Thinning Potion")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Sloth Potion")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Stupid Potion")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Misfortune Potion")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "New Formula")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Mobile Lab")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Resistance Is Futile")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Warding Potion")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Cleanse Potion")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Syringe")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Double Dip")
	SkillLibrary.give_skill_to_actor(%Sydney.get_node("Actor"), "Pandemic")
