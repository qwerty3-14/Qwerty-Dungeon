@icon("uid://cnjnbhuxmpamd")
extends StatusEffect


var enhanced : bool = false
var bonus : AttrBonus = AttrBonus.new(-8, "Misfortune")
var en_bonus : AttrBonus = AttrBonus.new(-12, "Misfortune")

func _on_ready() -> void:
	if actor:
		if enhanced:
			actor.luck.add_bonus(en_bonus)
			description = "Reduces lck by 12"
		else:
			actor.luck.add_bonus(bonus)
			description = "Reduces lck by 8"


func _on_tree_exiting() -> void:
	if actor:
		if enhanced:
			actor.luck.remove_bonus(en_bonus)
		else:
			actor.luck.remove_bonus(bonus)
