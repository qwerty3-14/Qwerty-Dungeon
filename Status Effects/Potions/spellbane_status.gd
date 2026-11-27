@icon("uid://4fip3icu17ec")
extends StatusEffect

var enhanced : bool = false
var bonus : AttrBonus = AttrBonus.new(-4, "Spellbane Potion")
var en_bonus : AttrBonus = AttrBonus.new(-6, "Spellbane Potion")

func _on_ready() -> void:
	if actor:
		if enhanced:
			actor.potency.add_bonus(en_bonus)
			description = "Reduces pot by 6"
		else:
			actor.potency.add_bonus(bonus)
			description = "Reduces pot by 4"
	


func _on_tree_exiting() -> void:
	if actor:
		if enhanced:
			actor.potency.remove_bonus(en_bonus)
		else:
			actor.potency.remove_bonus(bonus)
