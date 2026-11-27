extends Skill

var bonus : AttrBonus = AttrBonus.new(-100, "Awful Luck")

func _on_aquired_by_actor():
	actor_parent.luck.add_bonus(bonus)
