extends Node
class_name SkillRune

var rune : Rune
var skill_key : String
var skill : Skill

func _init(_skill_key : String):
	skill_key = _skill_key

func _ready() -> void:
	if get_parent() is Rune:
		rune = get_parent()
		rune.equiped.connect(_on_rune_equipped)
		rune.unequiped.connect(_on_rune_unequipped)
	else:
		push_error("parent must be rune")

func _on_rune_equipped(actor : Actor):
	skill = SkillLibrary.pckd_scene_dict[skill_key].instantiate()
	actor.learn_skill(skill)

func _on_rune_unequipped(actor : Actor):
	actor.remove_skill(skill)
