@icon("uid://cgda20fsxq3jv")
extends StatusEffect


var enhanced : bool = false
var bonus : AttrBonus = AttrBonus.new(-8, "Stupid")
var en_bonus : AttrBonus = AttrBonus.new(-12, "Stupid")

func _on_ready() -> void:
	if actor:
		if enhanced:
			actor.intelligence.add_bonus(en_bonus)
			description = "Reduces int by 12"
		else:
			actor.intelligence.add_bonus(bonus)
			description = "Reduces int by 8"


func _on_tree_exiting() -> void:
	if actor:
		if enhanced:
			actor.intelligence.remove_bonus(en_bonus)
		else:
			actor.intelligence.remove_bonus(bonus)
