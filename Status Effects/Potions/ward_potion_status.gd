extends StatusEffect

var bonus_ward : AttrBonus = AttrBonus.new(4, "Warding Potion")

func _on_ready() -> void:
	parent.warding.add_bonus(bonus_ward)
	description = "Grants 4 warding"


func _on_tree_exiting() -> void:
	parent.warding.remove_bonus(bonus_ward)
