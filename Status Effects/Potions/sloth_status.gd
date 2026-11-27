@icon("uid://r1gjtmu0c2fa")
extends StatusEffect


var enhanced : bool = false
var bonus : AttrBonus = AttrBonus.new(-6, "Sloth")
var en_bonus : AttrBonus = AttrBonus.new(-9, "Sloth")

func _on_ready() -> void:
	if actor:
		if enhanced:
			actor.speed.add_bonus(en_bonus)
			description = "Reduces con by 9"
		else:
			actor.speed.add_bonus(bonus)
			description = "Reduces con by 6"


func _on_tree_exiting() -> void:
	if actor:
		if enhanced:
			actor.speed.remove_bonus(en_bonus)
		else:
			actor.speed.remove_bonus(bonus)
