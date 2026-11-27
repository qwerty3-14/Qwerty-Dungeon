@icon("uid://b8e8pcfd7he")
extends StatusEffect

var enhanced : bool = false
var bonus : AttrBonus = AttrBonus.new(-4, "Weak Potion")
var en_bonus : AttrBonus = AttrBonus.new(-6, "Weak Potion")

func _on_ready() -> void:
	if actor:
		if enhanced:
			actor.might.add_bonus(en_bonus)
			description = "Reduces mgt by 6"
		else:
			actor.might.add_bonus(bonus)
			description = "Reduces mgt by 4"


func _on_tree_exiting() -> void:
	if actor:
		if enhanced:
			actor.might.remove_bonus(en_bonus)
		else:
			actor.might.remove_bonus(bonus)
