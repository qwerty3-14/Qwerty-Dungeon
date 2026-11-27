@icon("uid://ph8sqbx3nryh")
extends StatusEffect


var enhanced : bool = false
var bonus : AttrBonus = AttrBonus.new(-6, "Thinning")
var en_bonus : AttrBonus = AttrBonus.new(-9, "Thinning")

func _on_ready() -> void:
	if actor:
		var before_con : int = actor.constitution.value
		if enhanced:
			actor.constitution.add_bonus(en_bonus)
			description = "Reduces con by 9"
		else:
			actor.constitution.add_bonus(bonus)
			description = "Reduces con by 6"
		var take_damage : int = (before_con - actor.constitution.value) * 3
		if take_damage > 0:
			parent.receive_damage(Damage.new(take_damage))


func _on_tree_exiting() -> void:
	if actor:
		if enhanced:
			actor.constitution.remove_bonus(en_bonus)
		else:
			actor.constitution.remove_bonus(bonus)
